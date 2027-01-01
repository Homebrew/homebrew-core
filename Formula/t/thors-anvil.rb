class ThorsAnvil < Formula
  desc "Set of modern C++20 libraries for writing interactive Web-Services"
  homepage "https://github.com/Loki-Astari/ThorsAnvil"
  url "https://github.com/Loki-Astari/ThorsAnvil.git",
      tag:      "14.0.2",
      revision: "165b82f14e70dee5dc2152f81c2bff613ef1fcf2"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "c147bdb58d252d9f7fb4ab2b104acfb5e2986d2115f36f590afcc448462c8f2e"
    sha256 cellar: :any, arm64_golden_gate: "e978e55542aa9e6ad58537a9020719969c0295010baad58034444c96af711ef5"
    sha256 cellar: :any, arm64_tahoe:       "9aebf697f82121a6eb4c0e07ffea8ceb879bf0abe09d7b5ca2c849ef9817bdfc"
    sha256 cellar: :any, arm64_sequoia:     "d81951d5533338998851aab5f8ad370b3c6fbcf7211fb53efefcec0e17d88ed9"
    sha256 cellar: :any, arm64_linux:       "1e7102bf42d64a4150bfdf2d793bc57c5e01c93536d332a52f826e84eb6c8d88"
    sha256 cellar: :any, x86_64_linux:      "0cafa7879ed63ec724ccd54f7ec2352a6270268b0f949d3922d28204eb1ff905"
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
