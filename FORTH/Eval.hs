module Eval where
-- This file contains definitions for functions and operators

import Val

-- main evaluation function for operators and 
-- built-in FORTH functions with no output
-- takes a string and a stack and returns the stack
-- resulting from evaluation of the function
eval :: String -> [Val] -> [Val]
-- Multiplication
-- if arguments are integers, keep result as integer
eval "*" (Integer x: Integer y:tl) = Integer (y*x) : tl
-- if any argument is float, make result a float
eval "*" (x:y:tl) = (Real $ toFloat y * toFloat x) : tl 
-- any remaining cases are stacks too short
eval "*" _ = error("Stack underflow")

-- Addition
eval "+" (Integer x: Integer y:tl) = Integer (y+x) : tl
eval "+" (x:y:tl) = (Real $ toFloat y + toFloat x) : tl
eval "+" _ = error("Stack underflow")

-- Subtraction
eval "-" (Integer x: Integer y:tl) = Integer (y-x) : tl
eval "-" (x:y:tl) = (Real $ toFloat y - toFloat x) : tl
eval "-" _ = error("Stack underflow")

-- Division 
eval "/" (Integer x: Integer y:tl) = if x == 0 then error "Division by zero" else Real (fromIntegral y / fromIntegral x) : tl
eval "/" (x:y:tl) = if toFloat x == 0 then error "Division by zero" else Real (toFloat y / toFloat x) : tl
eval "/" _ = error("Stack underflow")

-- Power operator
eval "^" (x:y:tl) = Real (toFloat y ** toFloat x) : tl
eval "^" _ = error("Stack underflow")


-- Duplicate the element at the top of the stack
eval "DUP" (x:tl) = (x:x:tl)
eval "DUP" [] = error("Stack underflow")

-- this must be the last rule
-- it assumes that no match is made and preserves the string as argument
eval s l = Id s : l 


-- variant of eval with output
-- state is a stack and string pair
evalOut :: String -> ([Val], String) -> ([Val], String) 
-- print element at the top of the stack
evalOut "." (Id x:tl, out) = (tl, out ++ x)
evalOut "." (Integer i:tl, out) = (tl, out ++ (show i))
evalOut "." (Real x:tl, out) = (tl, out ++ (show x))
evalOut "." ([], _) = error "Stack underflow"

-- EMIT: print character with ASCII code from top of stack
evalOut "EMIT" (Integer i:tl, out) = (tl, out ++ [toEnum i])
evalOut "EMIT" (Real f:tl, out) = (tl, out ++ [toEnum (floor f)])
evalOut "EMIT" (_ , _) = error "Stack underflow"

-- CR: newline
evalOut "CR" (s, out) = (s, out ++ "\n")

-- STR: convert top of stack to string
evalOut "STR" (Id s:tl, out) = (Id s:tl, out)
evalOut "STR" (Integer i:tl, out) = (Id (show i):tl, out)
evalOut "STR" (Real f:tl, out) = (Id (show f):tl, out)

-- CONCAT2: pop two strings and push their concatenation
evalOut "CONCAT2" (Id s1:Id s2:tl, out) = (Id (s2 ++ s1):tl, out)
evalOut "CONCAT2" _ = error "Stack underflow"

-- CONCAT3: pop three strings and push concatenation
evalOut "CONCAT3" (Id s1:Id s2:Id s3:tl, out) = (Id (s3 ++ s2 ++ s1):tl, out)
evalOut "CONCAT3" _ = error "Stack underflow"

-- this has to be the last case
-- if no special case, ask eval to deal with it and propagate output
evalOut op (stack, out) = (eval op stack, out)