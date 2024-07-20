package valve.statistics

public abstract class StatisticalGrid<T> {
    private var _timeId: Int64
    private var _value: Option<T>

    public init() {
        _timeId = 0
        _value = None
    }

    public init(timeId: Int64, value: Option<T>) {
        this._timeId = timeId
        this._value = value
    }

    public mut prop timeId: Int64 {
        get() {
            return this._timeId
        }
        set(value) {
            this._timeId = value
        }
    }

    public mut prop value: Option<T> {
        get() {
            return this._value
        }
        set(value) {
            this._value = value
        }
    }

    public open func valueAdd(value: Option<T>):Unit
}
