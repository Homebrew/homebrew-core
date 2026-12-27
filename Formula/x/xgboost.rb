class Xgboost < Formula
  desc "Scalable, Portable and Distributed Gradient Boosting Library"
  homepage "https://xgboost.ai/"
  url "https://github.com/dmlc/xgboost/releases/download/v3.5.0/xgboost-src-3.5.0.tar.gz"
  sha256 "f49f05cfdc90b35fcce43fc9ad5447cdff5e46dc732800ab4b07a0bfe7352e6d"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "72f640e8b7072861305ebdf36961c7242091a1f55f210df7f50e5decfb52a069"
    sha256 cellar: :any, arm64_golden_gate: "ea7cb08a554134da509084c488f414d3c0f6f90392e486c847976e502bbccf2f"
    sha256 cellar: :any, arm64_tahoe:       "b147cea50f05f31ea9c7b4a46f48ce0f2b92493339ac7d2162a5b2ca9112d17f"
    sha256 cellar: :any, arm64_sequoia:     "c35c9bec49256cf7655834a7f8c247fd8eb5f8036c2fb136940bcb71b0b0cf6e"
    sha256 cellar: :any, arm64_linux:       "d463b9304c9b9c74fb193608c046ce0f24faa56b7d23006d2b9bee90af71585d"
    sha256 cellar: :any, x86_64_linux:      "52b7979f0792f9741829917b6a23eff8540f843e4ccc23cce5e05764c39bc442"
  end

  depends_on "cmake" => :build

  on_macos do
    depends_on "libomp"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    pkgshare.install "demo"
  end

  test do
    cp_r (pkgshare/"demo"), testpath

    (testpath/"test.cpp").write <<~CPP
      #include <xgboost/c_api.h>
      #include <iostream>

      int main() {
        std::string train_data = "#{testpath}/demo/data/agaricus.txt.train?format=libsvm";
        std::string config = "{\\"uri\\": \\"" + train_data + "\\", \\"silent\\": 0}";

        DMatrixHandle dtrain;
        if (XGDMatrixCreateFromURI(config.c_str(), &dtrain) != 0) {
          std::cerr << "Failed to load training data: " << train_data << std::endl;
          std::cerr << "Last error message: " << XGBGetLastError() << std::endl;
          return 1;
        }

        // Create booster and set parameters
        BoosterHandle booster;
        if (XGBoosterCreate(&dtrain, 1, &booster) != 0) {
          std::cerr << "Failed to create booster" << std::endl;
          return 1;
        }
        if (XGBoosterSetParam(booster, "max_depth", "2") != 0) {
          std::cerr << "Failed to set parameter" << std::endl;
          return 1;
        }
        if (XGBoosterSetParam(booster, "eta", "1") != 0) {
          std::cerr << "Failed to set parameter" << std::endl;
          return 1;
        }
        if (XGBoosterSetParam(booster, "objective", "binary:logistic") != 0) {
          std::cerr << "Failed to set parameter" << std::endl;
          return 1;
        }

        // Train the model
        for (int iter = 0; iter < 10; ++iter) {
          if (XGBoosterUpdateOneIter(booster, iter, dtrain) != 0) {
            std::cerr << "Failed to update booster" << std::endl;
            return 1;
          }
        }

        // Free resources
        XGBoosterFree(booster);
        XGDMatrixFree(dtrain);

        std::cout << "Test completed successfully" << std::endl;
        return 0;
      }
    CPP

    system ENV.cxx, "test.cpp", "-I#{include}", "-L#{lib}", "-lxgboost", "-o", "test"
    system "./test"
  end
end
