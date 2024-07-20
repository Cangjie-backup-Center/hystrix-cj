package valve.statement


/**
    属性类，目前用于读宏的参数
 */
public class Property {
    private var _key: Option<String>
    private var _value: Option<String>
    public init() {
        _key = None
        _value = None
    }
    public init(key: Option<String>, value: Option<String>) {
        this._key = key
        this._value = value
    }
    public mut prop key: Option<String> {
        get() {
            return _key
        }
        set(value) {
            this._key = value
        }
    }
    public mut prop value: Option<String> {
        get() {
            return _value
        }
        set(value) {
            this._value = value
        }
    }
}