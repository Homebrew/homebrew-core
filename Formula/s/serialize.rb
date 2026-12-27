class Serialize < Formula
  desc "Single-header bitpacking serializer for C++ aimed at game networking"
  homepage "https://github.com/mas-bandwidth/serialize"
  url "https://github.com/mas-bandwidth/serialize/archive/refs/tags/v2.3.0.tar.gz"
  sha256 "0712c7a86513d74f06b8c9cde8303ef6d46765b774f6e16e35af9e6ceaa4eb82"
  license "BSD-3-Clause"
  compatibility_version 1

  bottle do
    manifest_sha256 "bb5fcaa57a74c4a71b061087bcf9068514a993e77e7d82114b745aafa8eb6f1e"
    sha256 cellar: :any_skip_relocation, all: "832c79552f9b19a3f4e3811f140c9ce4fe6a2b0b4017df77fae063cf4934ffa3"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DSERIALIZE_BUILD_TESTS=OFF", *std_cmake_args
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <serialize.h>
      int main()
      {
          uint8_t buffer[64];
          memset( buffer, 0, sizeof( buffer ) );
          serialize::WriteStream writer( buffer, 64 );
          uint32_t written = 12345;
          writer.SerializeBits( written, 14 );
          writer.Flush();
          serialize::ReadStream reader( buffer, writer.GetBytesProcessed() );
          uint32_t value = 0;
          reader.SerializeBits( value, 14 );
          return value == 12345 ? 0 : 1;
      }
    CPP
    system ENV.cxx, "test.cpp", "-I#{include}", "-o", "test"
    system "./test"
  end
end
