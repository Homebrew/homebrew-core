class Cmigemo < Formula
  desc "Migemo is a tool that supports Japanese incremental search with Romaji"
  homepage "https://www.kaoriya.net/software/cmigemo"
  url "https://github.com/koron/cmigemo/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "5b7c1661c7453844b4f1a316d1441477b3c898dae1feaf8db95fba4ca2d02e8e"
  license all_of: [
    "MIT",
    "GPL-2.0-or-later", # SKK-JISYO.L
  ]
  version_scheme 1

  bottle do
    manifest_sha256 "97f1df4eeafeca773615cd1918d59073648c6671def53ccd6591a51553501dc8"
    sha256 cellar: :any,                 arm64_golden_gate: "457d81dd9101c789a5844edb826b1665fb39ccbf780a4ca6572b1c0b0910da23"
    sha256 cellar: :any,                 arm64_tahoe:       "b8bf233fe044c8a2bd5bc24fc9bf11eed7aeb0464f67bd7d7ad48f6d9e8edbbf"
    sha256 cellar: :any,                 arm64_sequoia:     "68bc0630d1414e71d16c8a0f39add12897a7f874119a8eeae19e44f28df8706c"
    sha256 cellar: :any,                 arm64_sonoma:      "f5e1a00386582c24b8b0659a907f9f92a52aa22a428d054969d180f43d2a340a"
    sha256 cellar: :any,                 arm64_ventura:     "4da77419c2e50f2a97340f7d6ad6a125895c46ed40900ba6c60ffb73256185c3"
    sha256 cellar: :any,                 arm64_monterey:    "772f9659f6828e8404a849a9f52accab024a59e012d7b1c671a47facf7afdead"
    sha256 cellar: :any,                 arm64_big_sur:     "231afa328130c08c9ae6429cedbd5221633dca46fa478477f5ff441ec6c1ff8a"
    sha256 cellar: :any,                 sonoma:            "98d5b0ab1db6fa4d3ce9aea1932b88cf9dd973e1130a0fe1a5803bfd69fa8012"
    sha256 cellar: :any,                 ventura:           "20da1760b82a2a4b9857dbddc20f48ea095f655df971cf06d3dcfa9abc2932d5"
    sha256 cellar: :any,                 monterey:          "19cbf239012e58e7d04dafdf6b10b52f46331f1db420343d7a51331f98b86395"
    sha256 cellar: :any,                 big_sur:           "a113cec93a42734d9751b9199f7aef92d77649d7921128f9f04d83260dd0effb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e6b4c7d33ec77482edaa20121f9060c0661de32d941565e67da798e5adc37b8c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3551bebcc00f059d5acf9e60c4e757596c4c8349cb2870a00fcfdb75aa079db1"
  end

  head do
    url "https://github.com/koron/cmigemo.git", branch: "main"
    depends_on "zstd"
  end

  depends_on "cmake" => :build

  uses_from_macos "perl" => :build

  # Build script downloads https://skk-dev.github.io/dict/SKK-JISYO.L.gz but it
  # is unversioned so using the file from corresponding GitHub repository
  resource "SKK-JISYO.L" do
    url "https://raw.githubusercontent.com/skk-dev/dict/92805b63e10b16fc3724d8ec5e0e0977a91dc136/SKK-JISYO.L.gz"
    version "92805b63e10b16fc3724d8ec5e0e0977a91dc136"
    sha256 "4236e1ae2ba667520922fc5aa406f77d8e30f3590421d34f41f46af641bb48aa"

    livecheck do
      url "https://api.github.com/repos/skk-dev/dict/branches/gh-pages"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  deny_network_access!

  def install
    (buildpath/"build/dict").install resource("SKK-JISYO.L")

    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  def caveats
    <<~EOS
      See also https://github.com/emacs-jp/migemo to use cmigemo with Emacs.
      You will have to save as migemo.el and put it in your load-path.
    EOS
  end

  test do
    output = pipe_output("#{bin}/cmigemo -q -d #{pkgshare}/utf-8/migemo-dict", "kaki\n", 0)
    assert_match "かき", output
    assert_match "カキ", output
  end
end
