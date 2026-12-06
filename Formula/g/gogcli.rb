class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.48.3.tar.gz"
  sha256 "1d92a58b39d52d9aba8bfac5541c21389037d8136ce31f20ec1d6a92588bee67"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "7504a1649c31bd3cfb36b95e9081bc12a817df7ba1ecf3e0f963c5b9e045639a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cd35e652104253df6af8833ad03a7bfb90945577821097946ef3ebf7cd47293e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "479a36c3bd3e3532af0e611709675e69d89f1eebaf1a843698082cdf20533b13"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0dc7cb3dc2244a892cc32aa1ae2bc509cc277ca6262354a5bb55eca277261c8d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "31009e2919acc0179407adba52abea071a6ca59710aeef29c9fc67e9fa4e2921"
    sha256 cellar: :any,                 x86_64_linux:      "2587839c0f7530b98d3a8f18e0cb2de34c9a0e25ebb93feafb309ccd883cbcc0"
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
