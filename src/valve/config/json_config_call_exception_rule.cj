package hystrix_cj.valve.config

import stdx.serialization.serialization.*

class JsonConfigCallExceptionRule <: Serializable<JsonConfigCallExceptionRule>{
    var statisticalSecond: Option<Int64>=60
    var count: Option<Int64>=1000
    var durationSecond: Option<Int64>=60

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<Int64>>("statisticalSecond", statisticalSecond))
        .add(field<Option<Int64>>("count", count))
        .add(field<Option<Int64>>("durationSecond", durationSecond))
    }

    public static func deserialize(dm: DataModel): JsonConfigCallExceptionRule {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigCallExceptionRule()
        result.statisticalSecond = Option<Int64>.deserialize(dms.get("statisticalSecond"))
        result.count = Option<Int64>.deserialize(dms.get("count"))
        result.durationSecond = Option<Int64>.deserialize(dms.get("durationSecond"))
        return result
    }
}