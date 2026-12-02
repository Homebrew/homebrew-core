class Libphonenumber < Formula
  desc "C++ Phone Number library by Google"
  homepage "https://github.com/google/libphonenumber"
  url "https://github.com/google/libphonenumber/archive/refs/tags/v9.0.44.tar.gz"
  sha256 "ed3f2dd91e95d9c865772b62e51133eb5c8ca20f5a15e5f4064b4cc67d199185"
  license "Apache-2.0"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "cf3bc4d23923df1f49cfe24157e838516ab3e9867ff910247bb63cb61bd4b202"
    sha256 cellar: :any, arm64_golden_gate: "24a01473333e43ac36fdb794f5c17c8fa5d5ed6f23d3df264f0e99e3969e0bb4"
    sha256 cellar: :any, arm64_tahoe:       "f30f61ffcc95cee7cb6e865988afc1fae2939c1edf5caf683343ad84d33784d8"
    sha256 cellar: :any, arm64_sequoia:     "e1aaf74a14a58ce6a5fca4ac99957255de16da2340eca7ee7c66a66be69f3854"
    sha256 cellar: :any, arm64_linux:       "027c4022d048800b104b1620af814b278d5c1fa551bff88b0a27c1e413dcfd75"
    sha256 cellar: :any, x86_64_linux:      "6403dd8e226f5db2dbb538929a20396d9643ce747529c5d8bf84dabf28ae2a3a"
  end

  depends_on "cmake" => [:build, :test]
  depends_on "openjdk" => :build
  depends_on "abseil"
  depends_on "icu4c@79"
  depends_on "protobuf"

  deny_network_access!

  def install
    ENV.append_to_cflags "-Wno-sign-compare" # Avoid build failure on Linux.
    system "cmake", "-S", "cpp", "-B", "build",
                    "-DCMAKE_CXX_STANDARD=17", # keep in sync with C++ standard in abseil.rb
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
      cmake_minimum_required(VERSION 3.14)
      set(CMAKE_CXX_STANDARD 17)
      project(test LANGUAGES CXX)
      find_package(Boost COMPONENTS date_time system thread)
      find_package(libphonenumber CONFIG REQUIRED)
      add_executable(test test.cpp)
      target_link_libraries(test libphonenumber::phonenumber-shared)
    CMAKE

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "./build/test"
  end
end
