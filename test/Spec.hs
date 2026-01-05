{-# LANGUAGE OverloadedStrings #-}

import Data.Aeson
import Duration.Core
import Test.Hspec

main :: IO ()
main = hspec $ do
    describe "duration2seconds" $ do
        it "converts seconds correctly" $ do
            duration2seconds 10.0 Second `shouldBe` DurationSeconds 10.0
        it "converts minutes correctly" $ do
            duration2seconds 2.0 Minute `shouldBe` DurationSeconds 120.0
        it "converts hours correctly" $ do
            duration2seconds 1.0 Hour `shouldBe` DurationSeconds 3600.0
        it "converts days correctly" $ do
            duration2seconds 0.5 Day `shouldBe` DurationSeconds 43200.0
        it "converts milliseconds correctly" $ do
            duration2seconds 1000.0 Ms `shouldBe` DurationSeconds 1.0
        it "converts microseconds correctly" $ do
            duration2seconds 1000.0 Us `shouldBe` DurationSeconds 0.001
        it "converts nanoseconds correctly" $ do
            duration2seconds 1000.0 Ns `shouldBe` DurationSeconds 0.000001
        it "converts picoseconds correctly" $ do
            let expected = DurationSeconds 0.000000001
            let actual = duration2seconds 1000.0 Ps
            let epsilon = 1e-12
            (abs (getSeconds actual - getSeconds expected) < epsilon) `shouldBe` True

    describe "str2unit" $ do
        it "converts 's' to Second" $ do
            str2unit "s" `shouldBe` Right Second
        it "converts 'ms' to Ms" $ do
            str2unit "ms" `shouldBe` Right Ms
        it "converts 'us' to Us" $ do
            str2unit "us" `shouldBe` Right Us
        it "converts 'ns' to Ns" $ do
            str2unit "ns" `shouldBe` Right Ns
        it "converts 'ps' to Ps" $ do
            str2unit "ps" `shouldBe` Right Ps
        it "converts 'm' to Minute" $ do
            str2unit "m" `shouldBe` Right Minute
        it "converts 'h' to Hour" $ do
            str2unit "h" `shouldBe` Right Hour
        it "converts 'd' to Day" $ do
            str2unit "d" `shouldBe` Right Day
        it "returns Left for invalid unit" $ do
            str2unit "xyz" `shouldBe` Left "Unknown duration unit: xyz"
            str2unit "" `shouldBe` Left "Unknown duration unit: "

    describe "FromJSON DurationDto" $ do
        it "parses a valid duration object" $ do
            let json = "{\"duration\": 10, \"unit\": \"s\"}"
            decode json `shouldBe` Just (DurationDto 10.0 "s")
        it "fails to parse an invalid object" $ do
            let json = "\"invalid\""
            let decoded = decode json :: Maybe DurationDto
            decoded `shouldBe` Nothing
