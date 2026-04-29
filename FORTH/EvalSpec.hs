-- HSpec tests for Eval.hs
-- Execute: runhaskell EvalSpec.hs

import Test.Hspec
import Test.QuickCheck
import Control.Exception (evaluate)
import Val
import Eval

main :: IO ()
main = hspec $ do
    describe "eval" $ do
        context "*" $ do
            it "multiplies integers" $ do
                eval "*" [Integer 2, Integer 3] `shouldBe` [Integer 6]

            it "multiplies floats" $ do
                eval "*" [Integer 2, Real 3.0] `shouldBe` [Real 6.0]
                eval "*" [Real 3.0, Integer 3] `shouldBe` [Real 9.0]
                eval "*" [Real 4.0, Real 3.0] `shouldBe` [Real 12.0]

            it "errors on too few arguments" $ do
                evaluate (eval "*" []) `shouldThrow` errorCall "Stack underflow"
                evaluate (eval "*" [Integer 2]) `shouldThrow` errorCall "Stack underflow"

        context "DUP" $ do
            it "duplicates values" $ do
                eval "DUP" [Integer 2] `shouldBe` [Integer 2, Integer 2]
                eval "DUP" [Real 2.2] `shouldBe` [Real 2.2, Real 2.2]
                eval "DUP" [Id "x"] `shouldBe` [Id "x", Id "x"]

            it "errors on empty stack" $ do
                evaluate (eval "DUP" []) `shouldThrow` errorCall "Stack underflow"

        context "+" $ do
            it "adds integers and floats" $ do
                eval "+" [Integer 2, Integer 3] `shouldBe` [Integer 5]
                eval "+" [Integer 2, Real 3.0] `shouldBe` [Real 5.0]
                eval "+" [Real 1.5, Integer 2] `shouldBe` [Real 3.5]

            it "errors on too few arguments" $ do
                evaluate (eval "+" []) `shouldThrow` errorCall "Stack underflow"

        context "-" $ do
            it "subtracts with correct stack order" $ do
                eval "-" [Integer 2, Integer 5] `shouldBe` [Integer 3]
                eval "-" [Integer 2, Real 5.0] `shouldBe` [Real 3.0]

            it "errors on too few arguments" $ do
                evaluate (eval "-" [Integer 1]) `shouldThrow` errorCall "Stack underflow"

        context "/" $ do
            it "divides and returns Real" $ do
                eval "/" [Integer 3, Integer 6] `shouldBe` [Real 2.0]
                eval "/" [Integer 2, Real 7.5] `shouldBe` [Real 3.75]

            it "errors on division by zero" $ do
                evaluate (eval "/" [Integer 0, Integer 1]) `shouldThrow` errorCall "Division by zero"

        context "^" $ do
            it "computes power as floats" $ do
                eval "^" [Integer 3, Integer 2] `shouldBe` [Real 8.0]
                eval "^" [Integer 2, Real 2.5] `shouldBe` [Real (2.5 ** 2)]

    describe "evalOut" $ do
        context "." $ do
            it "prints top of stack" $ do
                evalOut "." ([Id "x"], "") `shouldBe` ([],"x")
                evalOut "." ([Integer 2], "") `shouldBe` ([], "2")
                evalOut "." ([Real 2.2], "") `shouldBe` ([], "2.2")

            it "errors on empty stack" $ do
                evaluate(evalOut "." ([], "")) `shouldThrow` errorCall "Stack underflow"

        context "EMIT" $ do
            it "emits characters from integer or float code" $ do
                evalOut "EMIT" ([Integer 65], "") `shouldBe` ([], "A")
                evalOut "EMIT" ([Real 66.9], "") `shouldBe` ([], "B")

            it "errors when stack empty or bad" $ do
                evaluate(evalOut "EMIT" ([], "")) `shouldThrow` errorCall "Stack underflow"

        context "CR" $ do
            it "adds newline to output" $ do
                evalOut "CR" ([Integer 1], "foo") `shouldBe` ([Integer 1], "foo\n")

        context "STR" $ do
            it "converts values to string on top of stack" $ do
                evalOut "STR" ([Integer 12], "") `shouldBe` ([Id "12"], "")
                evalOut "STR" ([Real 3.5], "") `shouldBe` ([Id "3.5"], "")
                evalOut "STR" ([Id "x"], "") `shouldBe` ([Id "x"], "")

        context "CONCAT2" $ do
            it "concatenates two strings" $ do
                evalOut "CONCAT2" ([Id "b", Id "a"], "") `shouldBe` ([Id "ab"], "")

            it "errors on non-strings or too few args" $ do
                evaluate(evalOut "CONCAT2" ([Id "a", Integer 1], "")) `shouldThrow` errorCall "Stack underflow"

        context "CONCAT3" $ do
            it "concatenates three strings" $ do
                evalOut "CONCAT3" ([Id "c", Id "b", Id "a"], "") `shouldBe` ([Id "abc"], "")

            it "errors on too few args" $ do
                evaluate(evalOut "CONCAT3" ([Id "a", Id "b"], "")) `shouldThrow` errorCall "Stack underflow"

        it "eval pass-through" $ do
            evalOut "*" ([Real 2.0, Integer 2], "blah") `shouldBe` ([Real 4.0], "blah")