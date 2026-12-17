class Marmot < Formula
  desc "Open-source data catalog exposing metadata to AI agents"
  homepage "https://marmotdata.io"
  url "https://github.com/marmotdata/marmot/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "3c76ee2d3ad618824eba1106af8f1b22ef447c4df2ea9d1297ebe4868a611998"
  license "MIT"
  head "https://github.com/marmotdata/marmot.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "df26162f7ae9611c2d2fb0b4381e7be3a8d6749112674537b50aab9b01a976ad"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a6100a7a413450f540e511c062e8fdc5a35618381e7a6347a4164e82b7ec4843"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6100a7a413450f540e511c062e8fdc5a35618381e7a6347a4164e82b7ec4843"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a6100a7a413450f540e511c062e8fdc5a35618381e7a6347a4164e82b7ec4843"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f308aeed0a14e80ef6cc07cee59394b0e1f3c57efb7ae55dd73af4fc860a03df"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "98a2939291d9bb537292291bd7cf7326e34fc4fbcb6e8910abc0135b99630d1d"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"
    ldflags = %W[-X github.com/marmotdata/marmot/internal/cmd.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:), "./cmd"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/marmot version")
    assert_match "MARMOT_SERVER_ENCRYPTION_KEY", shell_output("#{bin}/marmot generate-encryption-key")
  end
end
