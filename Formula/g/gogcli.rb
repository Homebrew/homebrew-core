class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.52.0.tar.gz"
  sha256 "67a0ad0302a012cca6bf88ab4503fbe3ae4466557cf9edf40b5a99d1b23fd208"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "0df11ea8f35a593062eca479589d2bc363d46166b7cc171655e56561b29bbc86"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbca233d63b4cc994e221486fb0879ca175a6524a737ee1d484e0a7af395b06a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ed93b8c78d18276039329bf4b0f4a46e351c397d5d999f68362eb4bfada429ba"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7491cf13cbcbd00491a9a87de855fb3ff552207d41b4d9370dd8482c4184afbb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8748fdb47e37d47bf853ee8f6c386ac4e23381ed89d1a32ba81b5eb67893440a"
    sha256 cellar: :any,                 x86_64_linux:      "0b0b5051deeb41e5782ef8d8f94dff28fc92ecdf51570313cbde3fa9d574b270"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/steipete/gogcli/internal/cmd.version=#{version}
      -X github.com/steipete/gogcli/internal/cmd.commit=#{tap.user}
      -X github.com/steipete/gogcli/internal/cmd.date=#{time.iso8601}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"gog"), "./cmd/gog"

    generate_completions_from_executable(bin/"gog", "completion", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gog --version")

    ENV["GOG_ACCOUNT"] = "example@example.com"
    output = shell_output("#{bin}/gog drive ls 2>&1", 10)
    assert_match "OAuth client credentials missing", output
  end
end
