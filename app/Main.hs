module Main (main) where

import qualified Data.ByteString.Char8 as BS
import qualified Data.ByteString.Lazy.Char8 as BL
import Duration.Core
import System.Exit (exitFailure)
import System.IO (hPutStrLn, stderr)

stdin2bytes :: IO BS.ByteString
stdin2bytes = BS.getLine

bytes2stdout :: BL.ByteString -> IO ()
bytes2stdout = BL.putStrLn

main :: IO ()
main = do
    bstr <- stdin2bytes
    case bs2output bstr of
        Left err -> do
            hPutStrLn stderr err
            exitFailure
        Right dto -> bytes2stdout (dto2bytes dto)
