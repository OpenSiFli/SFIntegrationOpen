//
//  NetManager.swift
//  YuanJuBian
//
//  Created by PerhapYs on 2021/12/16.
//

//使用
//let API = "userInfo"
//let param = TestParam()
//param.id = 1
//NetManager.request(url:API,method:.post, parameters: param,modelType: TestModel.self { responseModel in
//    // responseModel为ResponseModel类
//}

import Foundation
import Alamofire
import HandyJSON

enum ResponseError  :   Int {
    
    case    unkown      =    0
    case    success     =   200
    case    failure     =   500
    case    uploadFailure     =   300
    case    expaired    =   401
    case    beOffLine   =   402
}

protocol RequestBaseParam :Encodable{
    
    var page        :   Int { get }
    var limit       :   Int {get}
    //    var sign_str    :   String? {get}
}
protocol ResponseBaseParam : BaseModel{
    
    var total   :   Int?{ get }
    var per_page    :   Int?{ get }
    var curent_page :   Int{ get set }
    var last_page   :   Int?{ get }
}
struct RequestHeaders : HandyJSON{
    
    var timestamp       :   String?
    var token           :   String?
    var sign            :   String?
}

struct ResponseDefault : HandyJSON {}

struct ResponseData : HandyJSON{
    
    var code    :   Int?
    var msg     :   String?
    var data    :   Any?
}

struct ResponseModel<T:HandyJSON>{
    
    var errorCode       :   ResponseError = .unkown
    var errorMessage    :   String = "未知错误"
    var model           :   T?
    var models          :   [T?]?
    var resultData      :   Any?
    
    
    /// 是否成功
    /// - Returns: bool
    public func isSuccess()->Bool{
        return errorCode == .success;
    }
}

class NetManager {
    
    /// 单例
    public static var defualt : NetManager{
        struct Static {
            static let instance :NetManager = NetManager()
        }
        return Static.instance
    }
    
    /// 请求头
    var YJBHeaders : HTTPHeaders{
        get{
            var headers = RequestHeaders()
            headers.sign = ""
            headers.token = ""
            headers.timestamp = ""
            guard let jsonHeader = headers.toJSON() ,let jsonHeader = jsonHeader as? [String:String] else {
                return []
            }
            return HTTPHeaders.init(jsonHeader)
        }
    }
    
    /// 接口地址
    let RequestUrlHost : String = "http://10.23.10.198:8000/"
    
    /// 参数编码方式
    let YJBParameterEncoder : ParameterEncoder = URLEncodedFormParameterEncoder.default
}

extension NetManager{
    
    fileprivate static func InitDataRequest<Parameters: Encodable>(url:String,
                                                                   method:HTTPMethod = .post,
                                                                   parameters:Parameters? = nil
    ) -> DataRequest{
        
        var headers : HTTPHeaders = NetManager.defualt.YJBHeaders
        let encoder : ParameterEncoder = JSONParameterEncoder.default
        let requestUrl = url.jointHost()
        let contentTypeHeader = HTTPHeader.init(name: "Content-Type", value: "application/json");
        headers.add(contentTypeHeader)
        
        let request : DataRequest = AF.request(requestUrl, method: method, parameters: parameters, encoder: encoder, headers: headers, interceptor: nil, requestModifier: nil)
        return request
    }
    
    fileprivate static func InitFileUploadRequest(url:String,
                                                                   method:HTTPMethod = .post,
                                                                         fileURL:URL
    ) -> UploadRequest{
        let formData = MultipartFormData.init()
//        formData.contentType = "application/image"
        formData.append(fileURL, withName: "file")
        
        var headers : HTTPHeaders = NetManager.defualt.YJBHeaders
//        let encoder : ParameterEncoder = NetManager.defualt.YJBParameterEncoder
        let requestUrl = url.jointHost()
        let contentTypeHeader = HTTPHeader.init(name: "Content-Type", value: "multipart/form-data");
        headers.add(contentTypeHeader)
        
//        let request = AF.upload(fileURL,to: requestUrl,method: method, headers: headers);
        let request = AF.upload(multipartFormData:formData, to: requestUrl,method: method,headers: headers)
        return request
    }
}

typealias ResponseBlock<T:HandyJSON> = (_ responseModel:ResponseModel<T>) -> ()
typealias FailureBlock = (_ code:Int,_ msg:String) -> ()

extension NetManager{
    
    
    
    /// post 数据请求
    /// - Parameters:
    ///   - url: 接口地址
    ///   - parameters: 参数
    ///   - result: 响应结果
    public static func post(url:String,
                            parameters:[String:String]? = [:],
                            result:ResponseBlock<ResponseDefault>?){
        self.request(url: url, method:.post, parameters: parameters, resultBlock: result);
    }
    
    public static func upldad(url:String,fileUrl:URL,result:ResponseBlock<SFUploadFileResult>?){
        self.uploadRequest(url: url, fileUrl: fileUrl, modelType: SFUploadFileResult.self, result: result)
    }
    
    
    /// post  数据请求
    /// - Parameters:
    ///   - url: 接口地址
    ///   - parameters: 参数
    ///   - modelType: 响应数据模型
    ///   - result: 响应结果
    public static func post<T:HandyJSON>(url:String,
                                         parameters:[String:String]? = [:],
                                         modelType:T.Type,
                                         result:ResponseBlock<T>?){
        self.request(url: url,method: .post, parametersDic: parameters, modelType:modelType,resultBlock:result);
    }
    
    ///可无参数，无模型数据返回
    private static func request(url:String,
                                method:HTTPMethod = .post,
                                parametersDic:[String:String]? = [:],
                                resultBlock:ResponseBlock<ResponseDefault>?
                                ){
        self.request(url: url, method: method, parametersDic: parametersDic, modelType: ResponseDefault.self, resultBlock: resultBlock)
    }
    /// 可无参数
    private static func request<T:HandyJSON>(url:String,
                                             method:HTTPMethod = .post,
                                             parametersDic:[String:String]? = [:],
                                             modelType:T.Type,
                                             resultBlock:ResponseBlock<T>?
                                             ){
        self.request(url: url, method: method, parameters: parametersDic, modelType: modelType, resultBlock: resultBlock)
    }
    /// 无模型数据返回
    private static func request<Parameters: Encodable>(url:String,
                                                       method:HTTPMethod = .post,
                                                       parameters:Parameters,
                                                       resultBlock:ResponseBlock<ResponseDefault>?){
        self.request(url: url, method: method, parameters: parameters, modelType: ResponseDefault.self, resultBlock: resultBlock)
    }
    
    /// 数据模型返回
    private static func request<T:HandyJSON,Parameters: Encodable>(url:String,
                                                                   method:HTTPMethod = .post,
                                                                   parameters:Parameters,
                                                                   modelType:T.Type,
                                                                   resultBlock:ResponseBlock<T>?
                                                                   )
    {
        NetManager.InitDataRequest(url: url, method: method, parameters: parameters)
            .responseString(encoding: .utf8) { string in
                
                if let error = string.error{
                    print(error.errorDescription as Any)
                    guard let resultBlock = resultBlock else {
                        return
                    }
                    let responseModel = ResponseModel<T>()
                    resultBlock(responseModel)
                    return
                }
                self.response(modelType, string.value,resultBlock)
            }
    }
    
    private static func uploadRequest<T:HandyJSON>(url:String,
                                                   fileUrl:URL,
                                                   method:HTTPMethod = .post,
                                                   modelType:T.Type,
                                                   result:ResponseBlock<T>?
    )
    {
        NetManager.InitFileUploadRequest(url: url, fileURL: fileUrl)
            .responseString(encoding: .utf8) { string in
                guard let resultBlock = result else {
                    return
                }
                if let error = string.error{
                    print(error.errorDescription as Any)
                    
                    let responseModel = ResponseModel<T>()
                    resultBlock(responseModel)
                    return
                }
                self.response(modelType, string.value,resultBlock)
            }
    }
    
    
    fileprivate static func response<T:HandyJSON>
    (
        _ modelType:T.Type,
        _ responseData:String?,
        _ resultBlock:ResponseBlock<T>?
    ){
        guard let resultBlock = resultBlock else {
            return
        }
//        guard modelType != ResponseDefault.self else {
//            return
//        }
        var responseModel = ResponseModel<T>()
        let baseModel = ResponseData.deserialize(from: responseData)
        
        guard let baseModel = baseModel else {
            return resultBlock(responseModel)
        }
        responseModel.errorCode = ResponseError(rawValue: baseModel.code ?? 0) ?? .unkown
        if let _ = baseModel.msg{
            responseModel.errorMessage = baseModel.msg!
        }
        responseModel.resultData = baseModel.data
        
        // 当被转模型数据不存在,停止转模型.
        guard let data = baseModel.data else {
            
            return resultBlock(responseModel)
        }
        if let dataArray = data as? [Any]{          // 解析数组
            
            responseModel.models = [T].deserialize(from: dataArray)
            return resultBlock(responseModel)
        }
        else if let data = data as? [String : Any]{     //解析字典
            
            responseModel.model = T.deserialize(from: data)
            return resultBlock(responseModel)
        }
        else{   //原样返回Data数据
            return resultBlock(responseModel)
        }
    }
}

extension String{
    
    fileprivate func jointHost() -> String{
        
        let host = NetManager.defualt.RequestUrlHost
        guard !self.isEmpty else {
            return host
        }
        guard !self.contains("http") else {
            return self
        }
        return host + self
    }
}
