package valve.statement

from std import ast.*
from std import collection.*
import valve.constants.DefaultConstants

/**
   插码类，用于构造插入目标代码前后的语句
 */
public class InsertStatement {


    /*** 在目标代码前插入的语句，构造这样一段指令
    var valve_limiter_resourcelimiter = ResourceLimiter("def") 
    try { 
        valve_limiter_resourcelimiter.begin() 
        //目标代码
    */
    public func before(propertyOperator: PropertyOperator): ArrayList<Token> {
        let list: ArrayList<Token> = ArrayList<Token>()

        let resourceName = propertyOperator.getValueOrDefault("resource", DefaultConstants.DEFAULT_RESOURCE_NAME) //取资源名
        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.VAR)) //var 
        list.append(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter")) //变量名
        list.append(Token(TokenKind.ASSIGN))      //=
        list.append(Token(TokenKind.IDENTIFIER, "ResourceLimiter"))    //类型
        list.append(Token(TokenKind.LPAREN))                         // （
        list.append(Token(TokenKind.STRING_LITERAL, resourceName))  // 资源名称 ResourceLimiter类 init函数的参数
        list.append(Token(TokenKind.RPAREN))                // ）
        list.append(Token(TokenKind.NL)) 
        list.append(Token(TokenKind.TRY))                // try
        list.append(Token(TokenKind.LCURL))               // {
        list.append(Token(TokenKind.NL))

        list.append(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter"))    //变量名
        list.append(Token(TokenKind.DOT, "."))                          // .  点操作符
        list.append(Token(TokenKind.IDENTIFIER, "begin"))            //begin函数
        list.append(Token(TokenKind.LPAREN))           //(
        list.append(Token(TokenKind.RPAREN))           // )
        list.append(Token(TokenKind.NL))
        return list
    }

    /*** 插入到目标代码后台，构造这样一段指令
    } catch(e: BlockException) { 
        throw e                 
    } finally { 
        valve_limiter_resourcelimiter.close() 
    } 
    */
    public func after(propertyOperator: PropertyOperator): ArrayList<Token> {
        let list: ArrayList<Token> = ArrayList<Token>()
        list.append(Token(TokenKind.RCURL)) //}
        list.append(Token(TokenKind.CATCH)) //catch
        list.append(Token(TokenKind.LPAREN)) //(
        list.append(Token(TokenKind.IDENTIFIER, "blockException")) // blockException
        list.append(Token(TokenKind.COLON)) // 冒号
        list.append(Token(TokenKind.IDENTIFIER, "BlockException")) //Exception     
        list.append(Token(TokenKind.RPAREN)) // )
        list.append(Token(TokenKind.LCURL)) // {
        list.append(Token(TokenKind.NL))
        if (propertyOperator.getValueOrNone("fallback").isSome()) { //处理降级
            var functionName = propertyOperator.getValueOrNone("fallback").getOrThrow()
            if(functionName.contains(".")){
                let funCall:Array<String> = functionName.split(".",2,removeEmpty:true)
                let className=funCall[0]
                let methodName=funCall[1]
                list.append(Token(TokenKind.RETURN, "return")) //return                  // return
                list.append(Token(TokenKind.IDENTIFIER, className))
                list.append(Token(TokenKind.DOT, ".")) 
                list.append(Token(TokenKind.IDENTIFIER, methodName))
                list.append(Token(TokenKind.LPAREN)) //括号
                list.append(Token(TokenKind.RPAREN))
            }else{
                list.append(Token(TokenKind.RETURN, "return")) //return                  // return
                list.append(Token(TokenKind.IDENTIFIER, functionName)) // 函数名           //取宏属性配置的函数名
                list.append(Token(TokenKind.LPAREN)) //括号
                list.append(Token(TokenKind.RPAREN))
            }
        } else if (propertyOperator.getValueOrNone("fallbackFunc").isSome()) { //因为开始设计时，打算支持一种 fallbackExpression
            var functionName = propertyOperator.getValueOrNone("fallbackFunc").getOrThrow()
            if(functionName.contains(".")){
                let funCall:Array<String> = functionName.split(".",2,removeEmpty:true)
                let className=funCall[0]
                let methodName=funCall[1]
                list.append(Token(TokenKind.RETURN, "return")) //return                  // return
                list.append(Token(TokenKind.IDENTIFIER, className))
                list.append(Token(TokenKind.DOT, ".")) 
                list.append(Token(TokenKind.IDENTIFIER, methodName))
                list.append(Token(TokenKind.LPAREN)) //括号
                list.append(Token(TokenKind.RPAREN))
            }else{
                list.append(Token(TokenKind.RETURN, "return")) //return                  // return
                list.append(Token(TokenKind.IDENTIFIER, functionName)) // 函数名           //取宏属性配置的函数名
                list.append(Token(TokenKind.LPAREN)) //括号
                list.append(Token(TokenKind.RPAREN))
            }
        } else { //没有配置降级函数，抛出 BlockException异常
            list.append(Token(TokenKind.THROW, "throw")) //throw
            list.append(Token(TokenKind.IDENTIFIER, "blockException")) // e
        }

        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.RCURL)) // }
        list.append(Token(TokenKind.CATCH)) //catch
        list.append(Token(TokenKind.LPAREN)) //(
        list.append(Token(TokenKind.IDENTIFIER, "otherException")) // blockException
        list.append(Token(TokenKind.COLON)) // 冒号
        list.append(Token(TokenKind.IDENTIFIER, "Exception")) //Exception     
        list.append(Token(TokenKind.RPAREN)) // )
        list.append(Token(TokenKind.LCURL)) // {
        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter"))    //变量名
        list.append(Token(TokenKind.DOT, "."))                          // .  点操作符
        list.append(Token(TokenKind.IDENTIFIER, "fail"))            //begin函数
        list.append(Token(TokenKind.LPAREN))           //(
        list.append(Token(TokenKind.IDENTIFIER, "otherException"))
        list.append(Token(TokenKind.RPAREN))           // ) 
        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.THROW, "throw")) //throw
        list.append(Token(TokenKind.IDENTIFIER, "otherException")) // e
        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.RCURL)) //}
        list.append(Token(TokenKind.FINALLY, "finally")) //finally
        list.append(Token(TokenKind.LCURL)) //{
        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.IDENTIFIER, "valve_limiter_resourcelimiter")) //valve_limiter_resourcelimiter变量
        list.append(Token(TokenKind.DOT, ".")) // .操作符
        list.append(Token(TokenKind.IDENTIFIER, "close")) //close 函数名
        list.append(Token(TokenKind.LPAREN)) // （
        list.append(Token(TokenKind.RPAREN)) //  ）
        list.append(Token(TokenKind.NL))
        list.append(Token(TokenKind.RCURL))
        list.append(Token(TokenKind.NL))
        return list
    }
}