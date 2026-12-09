class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.49.0.tar.gz"
  sha256 "46da5aad07c534b3dd5b43a331e5cf18a52fb4ab2144fdf6a2c3e7b61ba35de7"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "e7204351e18969506164c3079a98ba72587a915e10f0dd1bd7db84587941766f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0b8d36ab973a466557b92f5e5ec1beeb110ec021df516b7b428285f09ca35456"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e113a04185d5fc9c5cef36d39d54b3d72da93c215ebd01b4f5a7a2762ae4c9b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83f4062412520f6a25139341de536fb45cf9b9a89fe380b79b625b94c547a2fe"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b0235628731d7c4de0946a4d3ff22eac90d2d865896ce0ba472ade91611e0e55"
    sha256 cellar: :any,                 x86_64_linux:      "4e633bbb8105b96f8b548074675f328ae1ac0e6c9ee3e7e94ffce7115c1b4c1b"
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
