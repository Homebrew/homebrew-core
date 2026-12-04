class Lego < Formula
  desc "Let's Encrypt client and ACME library"
  homepage "https://go-acme.github.io/lego/"
  url "https://github.com/go-acme/lego/archive/refs/tags/v5.9.0.tar.gz"
  sha256 "1940e536196917abb6db90230655702a294d0210a4b84a642d0f13139de36433"
  license "MIT"
  head "https://github.com/go-acme/lego.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "44747613ad961c93719f26e020f7baaf635b2453f704446dfaa1c51ed8293dcb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b6126f19c50204d69506dfff3922bb50f04ee5d02df1017f211467de2e6ef0ab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b6126f19c50204d69506dfff3922bb50f04ee5d02df1017f211467de2e6ef0ab"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b6126f19c50204d69506dfff3922bb50f04ee5d02df1017f211467de2e6ef0ab"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "089bae2bc8edd7879d59672a5f634242ccde362ff82da99c137501f807d76d01"
    sha256 cellar: :any,                 x86_64_linux:      "2a9b25066493597a226ae7122f5aba051d1cc6b65140ca7879c4d7ad46e0a10a"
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
