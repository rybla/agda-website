module AgdaWebsite.Utility where

toBaseName :: FilePath -> String
toBaseName path =
  let fileName = reverse $ takeWhile (/= '/') $ reverse path
   in if '.' `elem` fileName
        then reverse $ drop 1 $ dropWhile (/= '.') $ reverse fileName
        else fileName
