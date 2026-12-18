//
//  SFAllZipHelper.swift
//  SFIntegration
//
//  Created by congqiang on 2026/12/9.
//

import UIKit
import Zip
import SifliOtaSDK

class SFAllZipHelper: NSObject {
    private let fileManager = FileManager.default
    private let extractionDirectory: URL = FileManager.default.temporaryDirectory
        .appendingPathComponent("SFAllZip", isDirectory: true)
    private var ctrlFileURL: URL?
    private var imageFiles: [OtaV3ImageFileItem]?

    public func unzipAllZipFile(url:URL){
        ctrlFileURL = nil
        imageFiles = nil

        do {
            if fileManager.fileExists(atPath: extractionDirectory.path) {
                try fileManager.removeItem(at: extractionDirectory)
            }
            try fileManager.createDirectory(at: extractionDirectory, withIntermediateDirectories: true)
            try Zip.unzipFile(url, destination: extractionDirectory, overwrite: true, password: nil)

            guard let mapURL = fileManager.enumerator(at: extractionDirectory, includingPropertiesForKeys: nil)?
                .compactMap({ $0 as? URL })
                .first(where: { $0.lastPathComponent == "file_map.json" }),
                  let data = try? Data(contentsOf: mapURL),
                  let fileMap = try JSONSerialization.jsonObject(with: data) as? [String: [String: Any]] else {
                return
            }

            let extractedFiles = fileManager.enumerator(at: extractionDirectory, includingPropertiesForKeys: nil)?
                .compactMap({ $0 as? URL }) ?? []
            guard let ctrlURL = extractedFiles.first(where: { $0.lastPathComponent == "ctrl_packet.bin" }) else {
                return
            }

            var items = [OtaV3ImageFileItem]()
            for (fileName, metadata) in fileMap {
                guard let idNumber = metadata["id"] as? NSNumber,
                      let imageID = SFOtaV3ImageID(rawValue: idNumber.uint16Value),
                      let fileURL = extractedFiles.first(where: { $0.lastPathComponent == fileName }) else {
                    continue
                }
                let offset = (metadata["addr"] as? String).map { address in
                    address.hasPrefix("0x") || address.hasPrefix("0X")
                        ? String(address.dropFirst(2))
                        : address
                }
                items.append(OtaV3ImageFileItem(fileUrl: fileURL, imageId: imageID, hexOffset: offset))
            }

            ctrlFileURL = ctrlURL
            imageFiles = items
        } catch {
            SFLog.e("解压 AllZip 文件失败: \(error)")
        }
    }
    
    public func getCtrlFile()->URL?{
        return ctrlFileURL
    }
    
    public func getImageList()->Array<OtaV3ImageFileItem>?{
        return imageFiles
    }
}
