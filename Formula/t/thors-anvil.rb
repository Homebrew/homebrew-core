class ThorsAnvil < Formula
  desc "Set of modern C++20 libraries for writing interactive Web-Services"
  homepage "https://github.com/Loki-Astari/ThorsAnvil"
  url "https://github.com/Loki-Astari/ThorsAnvil.git",
      tag:      "14.0.2",
      revision: "165b82f14e70dee5dc2152f81c2bff613ef1fcf2"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "6d021e761fea1ba9d94c18a1664c845e4a9e439978586ebba61bf70db2ef9cad"
    sha256 cellar: :any, arm64_golden_gate: "b8f830dad77ee2cfdce406fdc409daa6605ce655e51f2bbd8b8bdf76f79b0113"
    sha256 cellar: :any, arm64_tahoe:       "274d23ac915fef50464218eff342547974875fa2ea5743ff2a4a3bbb3197c2a6"
    sha256 cellar: :any, arm64_sequoia:     "060b80613c4471ab987ca4754c1ff310ca5fba87ac090d8702daf56b08c699c5"
    sha256 cellar: :any, arm64_linux:       "ef760711f21ef12c52800917557664924c9f4edb6f54cad475c0d6d6414992a5"
    sha256 cellar: :any, x86_64_linux:      "744bf4b76ad390bbd0171c4549247c918b308e5b86dbd06946ea4a6939350d7d"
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
