class Libphonenumber < Formula
  desc "C++ Phone Number library by Google"
  homepage "https://github.com/google/libphonenumber"
  url "https://github.com/google/libphonenumber/archive/refs/tags/v9.0.46.tar.gz"
  sha256 "4b0bb4096b6b987af6acf2cd7a982307b865664ed32fa5431c07e682c234fa33"
  license "Apache-2.0"
  revision 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "502c878058b9a806a6689ddaee5dacfcbc5ae01c8a3a87522170f53681a2fa3c"
    sha256 cellar: :any, arm64_golden_gate: "e69f62d196fb2ec502dd35abeec9a5878d4d806422a47e621353971d081003b6"
    sha256 cellar: :any, arm64_tahoe:       "74ad77082118cfd32a845b6439d0a6adcd61c9d7c56ce749751888cf8163b117"
    sha256 cellar: :any, arm64_sequoia:     "d166599d19d60641a2bb4bb3fed34ec247517b552385cec4925476ea3ebbad22"
    sha256 cellar: :any, arm64_linux:       "f09049d135a36446afa9eb45b1d8fc49526b9dd5b021c20319ab77539b67c0b0"
    sha256 cellar: :any, x86_64_linux:      "0fb1dab842d8dc702d2efcddac3ec161e3f871e1bd2b64adb850db4d36539c42"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "abseil"
  depends_on "icu4c@79"
  depends_on "protobuf"

  deny_network_access!

  def install
    system "cmake", "-S", "cpp", "-B", "build",
                    "-DCMAKE_CXX_STANDARD=17", # keep in sync with C++ standard in abseil.rb
                    "-DREGENERATE_METADATA=OFF",
                    "-DUSE_BOOST=OFF",
                    "-DUSE_STDMUTEX=ON",
                     *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <phonenumbers/phonenumberutil.h>
      #include <phonenumbers/phonenumber.pb.h>
      #include <iostream>
      #include <string>

      using namespace i18n::phonenumbers;

      int main() {
        PhoneNumberUtil *phone_util_ = PhoneNumberUtil::GetInstance();
        PhoneNumber test_number;
        std::string formatted_number;
        test_number.set_country_code(1);
        test_number.set_national_number(6502530000ULL);
        phone_util_->Format(test_number, PhoneNumberUtil::E164, &formatted_number);
        if (formatted_number == "+16502530000") {
          return 0;
        } else {
          return 1;
        }
      }
    CPP

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 4.0)
      set(CMAKE_CXX_STANDARD 17)
      project(test LANGUAGES CXX)
      find_package(libphonenumber CONFIG REQUIRED)
      add_executable(test test.cpp)
      target_link_libraries(test libphonenumber::phonenumber-shared)
    CMAKE

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "./build/test"
  end
end
