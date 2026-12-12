class Labctl < Formula
  desc "CLI tool for interacting with iximiuz labs and playgrounds"
  homepage "https://labs.iximiuz.com/playgrounds"
  url "https://github.com/iximiuz/labctl/archive/refs/tags/v0.1.122.tar.gz"
  sha256 "21ebf8cef6aa86a0451c77bc46514bd8bbc159434962083b95549f567ee96025"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3c4bdb67de4f824c2a098f3291e66c042bd6adf9329197bcd8589a46c7553670"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6da7cf651eabcc867cc850969ab6da5e02c9ee0320de4c7a629340d97574b29f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6da7cf651eabcc867cc850969ab6da5e02c9ee0320de4c7a629340d97574b29f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6da7cf651eabcc867cc850969ab6da5e02c9ee0320de4c7a629340d97574b29f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "cd030cb7d95328ccc4be2e5f403019932a3700db8114a4f05f439a9f2fb1248b"
    sha256 cellar: :any,                 x86_64_linux:      "d47a0e74b6b7f98ec16778b1d699e1b3fcda592a6018e93697311ba2aa63bd21"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{tap.user}
      -X main.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/labctl --version")

    assert_match "Not logged in.", shell_output("#{bin}/labctl auth whoami 2>&1")
    assert_match "authentication required.", shell_output("#{bin}/labctl playground list 2>&1", 1)
  end
end
