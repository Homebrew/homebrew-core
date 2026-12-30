class ThorsAnvil < Formula
  desc "Set of modern C++20 libraries for writing interactive Web-Services"
  homepage "https://github.com/Loki-Astari/ThorsAnvil"
  url "https://github.com/Loki-Astari/ThorsAnvil.git",
      tag:      "14.0.2",
      revision: "165b82f14e70dee5dc2152f81c2bff613ef1fcf2"
  license "MIT"

  bottle do
    manifest_sha256 "1a098912a6f3a55210ba20e6bd96487f9b81c074a956caac80f2a09cd3e3bc56"
    sha256 cellar: :any, arm64_golden_gate: "0871d946f7696f334fa8d6426616e3e3e8c063ad4c4df771ad4aec7fdf6821c1"
    sha256 cellar: :any, arm64_tahoe:       "2544b7aa94ce443da0d0ae863a181e29ac0c6fba861c9eabca8fb341181a05c2"
    sha256 cellar: :any, arm64_sequoia:     "a5751ffc5b5c81c242e4c34f5e0f7120a5e67dcc0b66c9e54dcc50bf30d15a0d"
    sha256 cellar: :any, arm64_sonoma:      "78b1dada91506f410ed24d7e8e3fdeda40e9a42853a033d2590faec265c1d84e"
    sha256 cellar: :any, sonoma:            "7d8bb0fd63ab2d0f8d733c1f1166faa39fd2ed0aabe922300b5ad23e02147b6c"
    sha256 cellar: :any, arm64_linux:       "2bb706d4679b692f40111dd490c55d99aeaf64cadd63fba352fdbea47ccdfea1"
    sha256 cellar: :any, x86_64_linux:      "b5fcf673d47240a619240294336cf441c4aed32fb7635b6f3b0ec543b3e4465d"
  end

  depends_on "bc" => :build
  depends_on "cmake" => :build
  depends_on "boost"
  depends_on "libevent"
  depends_on "libyaml"
  depends_on "magic_enum" => :no_linkage
  depends_on "openssl@3"
  depends_on "snappy"

  conflicts_with "fast_float", because: "thors-anvil ships its own copy of fast_float"

  # Build runs unittests that binds on a port
  allow_network_access! :build

  def install
    ENV["COV"] = "gcov"
    # Workaround for failure when building with Xcode std::from_chars
    # src/Serialize/./StringInput.h:104:27: error: call to deleted function 'from_chars'
    ENV.append_to_cflags "-DNO_STD_SUPPORT_FROM_CHAR_DOUBLE=1" if DevelopmentTools.clang_build_version == 1700

    system "./configure", "--disable-vera",
                          "--disable-test-with-integration",
                          "--disable-test-with-mongo-query",
                          "--disable-Mongo-Service",
                          "--disable-slacktest",
                          *std_configure_args
    ENV["DISABLE_CONTROL_CODES"] = "TRUE"
    system "make", "-j", "1", "JOBS=" + ENV.make_jobs.to_s
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include "ThorSerialize/JsonThor.h"
      #include "ThorSerialize/SerUtil.h"
      #include <sstream>
      #include <iostream>
      #include <string>

      struct HomeBrewBlock
      {
          std::string             key;
          int                     code;
      };
      ThorsAnvil_MakeTrait(HomeBrewBlock, key, code);

      int main()
      {
          using ThorsAnvil::Serialize::jsonImporter;
          using ThorsAnvil::Serialize::jsonExporter;

          std::stringstream   inputData(R"({"key":"XYZ","code":37373})");

          HomeBrewBlock    object;
          inputData >> jsonImporter(object);

          if (object.key != "XYZ" || object.code != 37373) {
              std::cerr << "Fail";
              return 1;
          }
          std::cerr << "OK";
          return 0;
      }
    CPP
    system ENV.cxx, "-std=c++20", "test.cpp", "-o", "test",
           "-I#{include}", "-L#{lib}", "-lThorSerialize", "-lThorsLogging", "-ldl"
    system "./test"
  end
end
