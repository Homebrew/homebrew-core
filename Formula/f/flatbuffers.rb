class Flatbuffers < Formula
  desc "Serialization library for C++, supporting Java, C#, and Go"
  homepage "https://google.github.io/flatbuffers"
  url "https://github.com/google/flatbuffers/archive/refs/tags/v26.12.11.tar.gz"
  sha256 "e08a67d118193cde575ad720f8c153984cfa2309971343cf7196612e689cb301"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/google/flatbuffers.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "ba4c2e535220519bf50251f0f2f169146a2982d25b593f048cadeba9c82bf593"
    sha256 cellar: :any, arm64_golden_gate: "f8f6703237482c9bb0fd8c76cfed863e60172a733674955f8faf1016c3e83f62"
    sha256 cellar: :any, arm64_tahoe:       "1abe0b0f10febc8e4625b1600d89a3ce45eaae7dcd0370102a19b70e50abfdbd"
    sha256 cellar: :any, arm64_sequoia:     "eb00758b5637a732b756248af02421d9864d824c4734faa1c3e9c4b06fb5ba09"
    sha256 cellar: :any, arm64_linux:       "cf0b571ad4ba3996979bef1c1e4144983c2ebf653b3543204737428a5fada7aa"
    sha256 cellar: :any, x86_64_linux:      "9cde5c8d8901b073d93c3f1da57e836d6ff8aad3015e053df4002c2219be7685"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DFLATBUFFERS_BUILD_SHAREDLIB=ON",
                    "-DFLATBUFFERS_BUILD_TESTS=OFF",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    testfbs = <<~EOS
      // example IDL file

      namespace MyGame.Sample;

      enum Color:byte { Red = 0, Green, Blue = 2 }

      union Any { Monster }  // add more elements..

        struct Vec3 {
          x:float;
          y:float;
          z:float;
        }

        table Monster {
          pos:Vec3;
          mana:short = 150;
          hp:short = 100;
          name:string;
          friendly:bool = false (deprecated);
          inventory:[ubyte];
          color:Color = Blue;
        }

      root_type Monster;

    EOS
    (testpath/"test.fbs").write(testfbs)

    testjson = <<~EOS
      {
        pos: {
          x: 1,
          y: 2,
          z: 3
        },
        hp: 80,
        name: "MyMonster"
      }
    EOS
    (testpath/"test.json").write(testjson)

    system bin/"flatc", "-c", "-b", "test.fbs", "test.json"
  end
end
