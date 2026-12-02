class Lego < Formula
  desc "Let's Encrypt client and ACME library"
  homepage "https://go-acme.github.io/lego/"
  url "https://github.com/go-acme/lego/archive/refs/tags/v5.8.2.tar.gz"
  sha256 "ba36f64a4165241b8e07c496e2ad83d71c9e9d32a60766fc14ba17844036e5fd"
  license "MIT"
  head "https://github.com/go-acme/lego.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "8dc1ca6c9f95190a005ed1ed5ecf01d25480e4379cee7bcb56d45df457bf4bf7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "803ece081fe9325426fb328566984c32b5717d698dd903a21e059695642bc3b7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "803ece081fe9325426fb328566984c32b5717d698dd903a21e059695642bc3b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "803ece081fe9325426fb328566984c32b5717d698dd903a21e059695642bc3b7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "31cab4ce5196f74803ba5a188303ee54d08c033f98c67ed20b65e56b9a087c5f"
    sha256 cellar: :any,                 x86_64_linux:      "9c9c6a90a992424861ad8cc9f2c8c9eff09ad1eb2be5bef9635946d2a439a124"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=#{version}")
  end

  test do
    output = shell_output("#{bin}/lego run -a --email test@brew.sh --dns digitalocean -d brew.test 2>&1", 1)
    assert_match "some credentials information are missing: DO_AUTH_TOKEN", output

    output = shell_output(
      "DO_AUTH_TOKEN=xx #{bin}/lego run -a --email test@brew.sh --dns digitalocean -d brew.test 2>&1", 1
    )
    assert_match "No account exists with the provided key", output

    assert_match version.to_s, shell_output("#{bin}/lego -v")
  end
end
