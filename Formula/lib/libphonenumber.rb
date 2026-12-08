class Libphonenumber < Formula
  desc "C++ Phone Number library by Google"
  homepage "https://github.com/google/libphonenumber"
  url "https://github.com/google/libphonenumber/archive/refs/tags/v9.0.45.tar.gz"
  sha256 "8d852f586cf0288cc3fefae45301c9b97e50d6d4158882a021217ec9c344ab52"
  license "Apache-2.0"
  revision 1

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "0e7e4dca985b570b2faf04429339b494901d6b78de4fd274cd60d152bbc37911"
    sha256 cellar: :any, arm64_golden_gate: "a4e403cc78e303593b894e34b4685e637988ec8e22dec59bf80a38ddf413aaa2"
    sha256 cellar: :any, arm64_tahoe:       "3bde6db435bf248139728793e8c488d1892eb65dc0459fcc5bc201b7f9a4cd2d"
    sha256 cellar: :any, arm64_sequoia:     "359da3ed85b2a8291cc3fc7df08f3e8a0b1951b246c4b9619da0e10631bee57d"
    sha256 cellar: :any, arm64_linux:       "296aff21c2913af0742514ff7cb46538326fcbe99a30606b1da0276c040d3b3f"
    sha256 cellar: :any, x86_64_linux:      "564471f2d195885c8f02bcd632798173653deecaad06314820ad5b571ab7e4b5"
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
