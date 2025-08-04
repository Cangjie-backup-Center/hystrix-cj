package hystrix_cj.valve.config

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.collection.*

class JsonConfigResource <: Serializable<JsonConfigResource>{
    var resource: Option<String> = Option<String>.None
    var tpsRule:Option<JsonConfigTpsRule> = Option<JsonConfigTpsRule>.None
    var threadsRule:Option<JsonConfigThreadsRule> = Option<JsonConfigThreadsRule>.None
    var callExceptionRule:Option<JsonConfigCallExceptionRule> = Option<JsonConfigCallExceptionRule>.None
    var averageResponseTimeRule:Option<JsonConfigAverageResponseTimeRule> = Option<JsonConfigAverageResponseTimeRule>.None
    
    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<String>>("resource", resource))
        .add(field<Option<JsonConfigTpsRule>>("tpsRule",tpsRule))
        .add(field<Option<JsonConfigThreadsRule>>("threadsRule",threadsRule))
        .add(field<Option<JsonConfigCallExceptionRule>>("callExceptionRule",callExceptionRule))
        .add(field<Option<JsonConfigAverageResponseTimeRule>>("averageResponseTimeRule",averageResponseTimeRule))
    }

    public static func deserialize(dm: DataModel): JsonConfigResource {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigResource()
        result.resource = Option<String>.deserialize(dms.get("resource"))
        result.tpsRule = Option<JsonConfigTpsRule>.deserialize(dms.get("tpsRule"))
        result.threadsRule = Option<JsonConfigThreadsRule>.deserialize(dms.get("threadsRule"))
        result.callExceptionRule = Option<JsonConfigCallExceptionRule>.deserialize(dms.get("callExceptionRule"))
        result.averageResponseTimeRule = Option<JsonConfigAverageResponseTimeRule>.deserialize(dms.get("averageResponseTimeRule"))
        return result
    }
}