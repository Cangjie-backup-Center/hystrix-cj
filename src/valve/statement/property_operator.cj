package valve.statement

/**
辅助操作Property的类
*/
public class PropertyOperator {
    private var _propertys: ArrayList<Property>
    public init() {
        this._propertys = ArrayList<Property>()
    }
    public init(propertys: ArrayList<Property>) {
        this._propertys = propertys
    }
    public mut prop propertys: ArrayList<Property> {
        get() {
            return _propertys
        }
        set(value) {
            this._propertys = value
        }
    }
    //判断Property列表中是否存在指定的key
    public func hasKey(key: String): Bool {
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key) {
                return true
            }
        }
        return false
    }
    //判断Property列表中是否存在指定的key
    public func hasKey(key: Option<String>): Bool {
        if (!key.isSome()) {
            return false
        }
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key.getOrThrow()) {
                return true
            }
        }
        return false
    }
    //按key获取value，如果key不存在则返回None
    public func getValueOrNone(key: Option<String>): Option<String> {
        if (!key.isSome()) {
            return None
        }
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key.getOrThrow()) {
                return p.value
            }
        }

        return None
    }
    //按key获取value，如果key不存在则返回指定的默认值
    public func getValueOrDefault(key: Option<String>, defaultValue: String): String {
        if (!key.isSome()) {
            return defaultValue
        }
        for (p in _propertys) {
            if (p.key.isSome() && p.key.getOrThrow() == key.getOrThrow()) {
                return p.value.getOrThrow()
            }
        }
        return defaultValue
    }
}