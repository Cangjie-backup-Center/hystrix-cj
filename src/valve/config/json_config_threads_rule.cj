package hystrix_cj.valve.config

import stdx.serialization.serialization.*

class JsonConfigThreadsRule<: Serializable<JsonConfigThreadsRule>{
    var maxThreads: Option<Int64>=1000

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<Int64>>("maxThreads", maxThreads))
    }

    public static func deserialize(dm: DataModel): JsonConfigThreadsRule {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigThreadsRule()
        result.maxThreads = Option<Int64>.deserialize(dms.get("maxThreads"))
        return result
    }
}