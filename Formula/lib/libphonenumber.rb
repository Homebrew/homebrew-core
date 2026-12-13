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
    manifest_sha256 "e93280b01f26141a6e23f000bed2b04813dcfd986285fed6ee068bfd8f233fc2"
    sha256 cellar: :any, arm64_golden_gate: "349483da5df4da537c4c722d33d9ecaa68e2b513f1242899c6a271b150cfc243"
    sha256 cellar: :any, arm64_tahoe:       "a6d4a37ccb8c60b812ba86c4d86a0318adb0cd97b5185f7ec54abeb60a8edb4c"
    sha256 cellar: :any, arm64_sequoia:     "403a4ec09dddcd174842bbbbd58668c7b704e6412d730e7634454ae9be7f15bf"
    sha256 cellar: :any, arm64_linux:       "cbe10be2b7110b0f2fc724bbc2cd6137063eab656580f985e659d2ae27352d26"
    sha256 cellar: :any, x86_64_linux:      "d26029563b968e313b95237f109275cab3359cd68cd8b2bca2bbacc98398496a"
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
