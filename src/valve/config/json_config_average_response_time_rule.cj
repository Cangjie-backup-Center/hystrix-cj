package hystrix_cj.valve.config

import stdx.serialization.serialization.*

class JsonConfigAverageResponseTimeRule <: Serializable<JsonConfigAverageResponseTimeRule>{
    var statisticalSecond: Option<Int64>=60
    var avgTimeMillisecond: Option<Int64>=1000
    var minRequest: Option<Int64>=100
    var durationSecond: Option<Int64>=30

    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<Int64>>("statisticalSecond", statisticalSecond))
        .add(field<Option<Int64>>("avgTimeMillisecond", avgTimeMillisecond))
        .add(field<Option<Int64>>("minRequest", minRequest))
        .add(field<Option<Int64>>("durationSecond", durationSecond))
    }

    public static func deserialize(dm: DataModel): JsonConfigAverageResponseTimeRule {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigAverageResponseTimeRule()
        result.statisticalSecond = Option<Int64>.deserialize(dms.get("statisticalSecond"))
        result.avgTimeMillisecond = Option<Int64>.deserialize(dms.get("avgTimeMillisecond"))
        result.minRequest = Option<Int64>.deserialize(dms.get("minRequest"))
        result.durationSecond = Option<Int64>.deserialize(dms.get("durationSecond"))
        return result
    }
}