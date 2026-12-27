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
    manifest_sha256 "c4e4471bde8bedf54c524dacab48118532486830b5f056ce0b37bbf125dfd8e4"
    sha256 cellar: :any, arm64_golden_gate: "88bab49015ab6df1a19ed63d8b18993c876d05d0dc3e1fbdb85cce4faeae25a7"
    sha256 cellar: :any, arm64_tahoe:       "ad7624f26b197b42a6237e7bbd0facc15cc8873aa09b8104a8c7b1a8f9d81245"
    sha256 cellar: :any, arm64_sequoia:     "21a556021d9bd2774a4f27f6ca17a3227cac258b3d4f5c06a27351551a6c0e95"
    sha256 cellar: :any, arm64_linux:       "7e963fbeb510651b356453e7a8534c3c42905d1b2a5ef1637dce4d01cdd52c77"
    sha256 cellar: :any, x86_64_linux:      "1c5f2ce0f0a052ddd446d02b49ae1766b48d220e69b0d95647430d0372a6a696"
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
