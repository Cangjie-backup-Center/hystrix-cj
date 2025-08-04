package hystrix_cj.valve.config

import stdx.serialization.serialization.*
import stdx.encoding.json.*
import std.collection.*

class JsonConfigRoot <: Serializable<JsonConfigRoot>{
    var rules: Option<ArrayList<JsonConfigResource>> = Option<ArrayList<JsonConfigResource>>.None

    
    public func serialize(): DataModel {
        return DataModelStruct().add(field<Option<ArrayList<JsonConfigResource>>>("rules", rules))
    }

    /* 实现反序列化方法 */
    public static func deserialize(dm: DataModel): JsonConfigRoot {
        let dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        let result = JsonConfigRoot()
        result.rules = Option<ArrayList<JsonConfigResource>>.deserialize(dms.get("rules"))

        
        return result
    }
}