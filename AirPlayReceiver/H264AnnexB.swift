import Foundation

/// Converts H.264 Annex B access units into AVCC format expected by VideoToolbox.
/// A complete access unit may contain several NAL units; SPS/PPS should also be
/// extracted and passed to H264VideoDecoder.configure(sps:pps:).
enum H264AnnexB {
    enum ParseError: Error { case missingStartCode, emptyNAL, oversizedNAL }

    static func nalUnits(_ data: Data) throws -> [Data] {
        let bytes = [UInt8](data)
        func startCode(at i: Int) -> Int {
            guard i + 2 < bytes.count, bytes[i] == 0, bytes[i + 1] == 0 else { return 0 }
            if bytes[i + 2] == 1 { return 3 }
            if i + 3 < bytes.count && bytes[i + 2] == 0 && bytes[i + 3] == 1 { return 4 }
            return 0
        }
        var markers: [(Int, Int)] = []
        var i = 0
        while i < bytes.count {
            let length = startCode(at: i)
            if length > 0 {
                markers.append((i, length))
                i += length
            } else {
                i += 1
            }
        }
        guard !markers.isEmpty else { throw ParseError.missingStartCode }
        guard bytes[..<markers[0].0].allSatisfy({ $0 == 0 }) else {
            throw ParseError.missingStartCode
        }
        var units: [Data] = []
        for index in markers.indices {
            let start = markers[index].0 + markers[index].1
            let next = index + 1 < markers.count ? markers[index + 1].0 : bytes.count
            var end = next
            if index == markers.count - 1 {
                while end > start && bytes[end - 1] == 0 { end -= 1 }
            }
            guard end > start else { throw ParseError.emptyNAL }
            units.append(Data(bytes[start..<end]))
        }
        return units
    }

    static func avcc(_ data: Data) throws -> Data {
        let units = try nalUnits(data)
        var output = Data()
        for unit in units {
            guard unit.count <= Int(UInt32.max) else { throw ParseError.oversizedNAL }
            let size = UInt32(unit.count)
            output.append(contentsOf: [
                UInt8((size >> 24) & 0xff), UInt8((size >> 16) & 0xff),
                UInt8((size >> 8) & 0xff), UInt8(size & 0xff)
            ])
            output.append(unit)
        }
        return output
    }

    static func parameterSets(_ data: Data) throws -> (sps: Data?, pps: Data?) {
        let units = try nalUnits(data)
        let sps = units.first { ($0.first ?? 0) & 0x1f == 7 }
        let pps = units.first { ($0.first ?? 0) & 0x1f == 8 }
        return (sps, pps)
    }
}
