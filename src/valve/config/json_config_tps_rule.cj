package hystrix_cj.valve.config

import stdx.serialization.serialization.*

class JsonConfigTpsRule <: Serializable<JsonConfigTpsRule>{
    var statisticalSecond: Option<Int64>=60
    var count: Option<Int64>=1000

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<Int64>>("statisticalSecond", statisticalSecond)).add(field<Option<Int64>>("count", count))
    }

    public static func deserialize(dm: DataModel): JsonConfigTpsRule {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigTpsRule()
        result.statisticalSecond = Option<Int64>.deserialize(dms.get("statisticalSecond"))
        result.count = Option<Int64>.deserialize(dms.get("count"))
        return result
    }
}