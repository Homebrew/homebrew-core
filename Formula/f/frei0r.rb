class Frei0r < Formula
  desc "Minimalistic plugin API for video effects"
  homepage "https://frei0r.dyne.org/"
  url "https://github.com/dyne/frei0r/archive/refs/tags/v3.8.0.tar.gz"
  sha256 "e5b76f9ebe9b087117edcc51583920277f6b9676563838a215a5b8ae82d1d8b0"
  license "GPL-2.0-or-later"
  compatibility_version 1

  bottle do
    manifest_sha256 "909bc20775c6f6305d054a5e44cf66952d63e99d012d7b2c24194ca5dc4a8755"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "2af9fe849fdcd39760453edfcdcbeb7dbc07c135d93b8bd911368ea72ce63868"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a0c7e73eae1ce5d62baf8be28ec104d4e985c16425b1e19c519d0afe884d5ea4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "839b284fb1cd658fe014782c808028635ee7d03be95d0fa9e5950425afc947a6"
    sha256 cellar: :any,                 arm64_linux:       "54f97a42b538d8da09c4b45f59c507c2bccd54133bf51fb84c4cda4e1793b477"
    sha256 cellar: :any,                 x86_64_linux:      "65896c35fd1c1144e602de4a317a6e5fafd38898894e7f0ed3324b308f8db76d"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    # Skip the Linux-only `shadert0y` filter, which needs OpenGL/EGL from `mesa`
    inreplace "src/filter/CMakeLists.txt", "add_subdirectory (shadert0y)", ""

    args = %w[
      -DWITHOUT_OPENCV=ON
      -DWITHOUT_GAVL=ON
      -DWITHOUT_CAIRO=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <frei0r.h>

      int main()
      {
        int mver = FREI0R_MAJOR_VERSION;
        if (mver != 0) {
          return 0;
        } else {
          return 1;
        }
      }
    C
    system ENV.cc, "-L#{lib}", "test.c", "-o", "test"
    system "./test"
  end
end
