{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE NoImplicitPrelude #-}

{- |
Module      : Duration.Core
Description : Core logic for duration parsing and conversion.

This module provides data types and functions to handle time durations,
allowing for parsing from JSON, conversion between different units,
and serialization.
-}
module Duration.Core (
    -- * Types
    DurationSeconds (..),
    DurationDto (..),
    DurationUnit (..),
    InputDuration (..),

    -- * JSON and ByteString Conversion
    bytes2dto,
    bs2dto,
    dto2bytes,

    -- * Core Conversion Logic
    str2unit,
    dto2duration,
    duration2seconds,
    seconds2dto,
    input2seconds,
    input2dto,

    -- * High-Level Conversion Pipelines
    dto2odto,
    odto2odto,
    bs2output,
) where

import Prelude.Compat

import qualified Data.Text as T

import qualified Data.ByteString.Char8 as BS
import qualified Data.ByteString.Lazy.Char8 as BL

import Data.Aeson
import GHC.Generics (Generic)

-- | Represents a duration in seconds. This is the canonical representation.
newtype DurationSeconds = DurationSeconds {getSeconds :: Double}
    deriving (Eq, Show)

-- | Data Transfer Object for a duration, used for JSON serialization.
data DurationDto = DurationDto
    { duration :: Double
    -- ^ The numeric value of the duration.
    , unit :: T.Text
    -- ^ The unit of the duration (e.g., "s", "ms").
    }
    deriving (Eq, Show, Generic)

instance ToJSON DurationDto
instance FromJSON DurationDto

-- | Parses a lazy 'BL.ByteString' into a 'DurationDto'.
bytes2dto :: BL.ByteString -> Maybe DurationDto
bytes2dto = decode

-- | Parses a strict 'BS.ByteString' into a 'DurationDto'.
bs2dto :: BS.ByteString -> Maybe DurationDto
bs2dto = bytes2dto . BL.fromStrict

-- | Encodes a 'DurationDto' into a lazy 'BL.ByteString'.
dto2bytes :: DurationDto -> BL.ByteString
dto2bytes = encode

-- | Represents the supported time units.
data DurationUnit
    = Second
    | Ms
    | Us
    | Ns
    | Ps
    | Minute
    | Hour
    | Day
    deriving (Eq, Show)

-- | Represents a duration with a specific unit, parsed from input.
data InputDuration = InputDuration
    { durationValue :: Double
    -- ^ The numeric value.
    , durationUnit :: DurationUnit
    -- ^ The parsed unit.
    }
    deriving (Eq, Show)

{- | Converts a string representation of a unit to the 'DurationUnit' type.
Returns a 'Left' with an error message if the unit is unknown.
-}
str2unit :: T.Text -> Either String DurationUnit
str2unit "s" = Right Second
str2unit "ms" = Right Ms
str2unit "us" = Right Us
str2unit "ns" = Right Ns
str2unit "ps" = Right Ps
str2unit "m" = Right Minute
str2unit "h" = Right Hour
str2unit "d" = Right Day
str2unit s = Left ("Unknown duration unit: " ++ T.unpack s)

{- | Converts a 'DurationDto' to the internal 'InputDuration' representation.
This involves parsing the unit string.
-}
dto2duration :: DurationDto -> Either String InputDuration
dto2duration dto = do
    unit' <- str2unit (unit dto)
    return (InputDuration (duration dto) unit')

-- | Converts a value in a given 'DurationUnit' to 'DurationSeconds'.
duration2seconds :: Double -> DurationUnit -> DurationSeconds
duration2seconds v Second = DurationSeconds v
duration2seconds v Ms = DurationSeconds (v / 1000)
duration2seconds v Us = DurationSeconds (v / 1000 / 1000)
duration2seconds v Ns = DurationSeconds (v / 1000 / 1000 / 1000)
duration2seconds v Ps = DurationSeconds (v / 1000 / 1000 / 1000 / 1000)
duration2seconds v Minute = DurationSeconds (v * 60)
duration2seconds v Hour = DurationSeconds (v * 60 * 60)
duration2seconds v Day = DurationSeconds (v * 60 * 60 * 24)

-- | Converts 'DurationSeconds' back to a 'DurationDto' in seconds.
seconds2dto :: DurationSeconds -> DurationDto
seconds2dto s = DurationDto{duration = getSeconds s, unit = "s"}

-- | Converts an 'InputDuration' to 'DurationSeconds'.
input2seconds :: InputDuration -> DurationSeconds
input2seconds input = duration2seconds (durationValue input) (durationUnit input)

-- | Converts an 'InputDuration' to a 'DurationDto'.
input2dto :: InputDuration -> DurationDto
input2dto = seconds2dto . input2seconds

-- | Full conversion pipeline from one 'DurationDto' to another, normalized to seconds.
dto2odto :: DurationDto -> Either String DurationDto
dto2odto dto = do
    input <- dto2duration dto
    return (input2dto input)

-- | Helper to convert a 'Maybe' value to an 'Either', providing a default error.
maybeToEither :: e -> Maybe a -> Either e a
maybeToEither err Nothing = Left err
maybeToEither _ (Just a) = Right a

-- | Converts a 'Maybe DurationDto' to a normalized 'Either String DurationDto'.
odto2odto :: Maybe DurationDto -> Either String DurationDto
odto2odto m_dto = do
    dto <- maybeToEither "Empty input" m_dto
    dto2odto dto

{- | The main conversion function. Parses a bytestring, converts the duration
to seconds, and returns the result as a 'DurationDto'.
-}
bs2output :: BS.ByteString -> Either String DurationDto
bs2output = odto2odto . bs2dto
