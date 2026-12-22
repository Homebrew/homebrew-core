class Textql < Formula
  desc "Execute SQL against structured text like CSV or TSV"
  homepage "https://dinedal.github.io/textql/"
  url "https://github.com/dinedal/textql/archive/refs/tags/v2.2.0.tar.gz"
  sha256 "314dcb34b9845753f650efd1f4a75e8541b9698b6b16a3f30acc7e8e3bf720fd"
  license all_of: [
    "MIT",
    "BSD-3-Clause", # sqlparser/
  ]

  bottle do
    manifest_sha256 "7d4bf29a6431a2ae31d1af0f2ce3ce6d90b6265624b157353c9d8e8cb102ef16"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "073fa954f0d8209c27632cfef5f837c4bb92520b0be8c33ce304680865cd6f5e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "91ac651449c669ec2d5d34e1115b3df98e2842e199db7cdda90bdd8873f7dbfd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2de4e66d586a8d8bce8c93a5b465597efc70a2cd37a98403a87677ab15de2234"
    sha256 cellar: :any,                 arm64_linux:       "0137fbf343657d70e5f9875dd50d41452d101711973c1c0d5dff7a9a9df2d19b"
    sha256 cellar: :any,                 x86_64_linux:      "6f16c4e80a48e200bf55ac7044d721d171cb85d1106a1e7c961c13ab7e219c06"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1" if OS.linux? && Hardware::CPU.arm?
    system "go", "build", *std_go_args
    man1.install "man/textql.1"
  end

  test do
    assert_equal "3\n",
      pipe_output("#{bin}/textql -sql 'select count(*) from stdin'", "a\nb\nc\n")
  end
end
