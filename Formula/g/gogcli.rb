class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.50.0.tar.gz"
  sha256 "8e0f23d21cbf795a8b5d2967d6a6c1ca1884d6c149ca5f2ab6c1fe06b5e3af8f"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "dfa17b3691e4bbef62193d1a87501a620570e1c57a5ee303755768f5ffd0657d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b074188e10b3f0fab4c05f4c67a84e77c42736419d4d423c99f2203e0d75aab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c6ea36243af31e393d006ceec72ad1e77231ea47d1ef7961c033f6f01ad9a0b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f1b86633ec0caaf99c1723747ff1a65c597ab9feb6a5e4bdcd826a34977a9969"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "76b058c119b97c79a05fe0a279fb51bd4f97a036c35c54892b37fb1d942dc786"
    sha256 cellar: :any,                 x86_64_linux:      "a3fd798f4127e288838f447c946e051ecc067c32acd32bc3a197b80d4b771294"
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
