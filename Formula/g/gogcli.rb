class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.51.0.tar.gz"
  sha256 "8dfdbe03a340094a4d5a181867c7e1773e05df00c22394fd3f01d34cfe15e80a"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "3f0b0e0b38ddff0e49678b3370b0dd997875963f68d3835d94510e347ce031fd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7ff18478706b21c444973593a03c5649ed811561634964e3df153c403bd7e0e8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2ca87500edb43064d6dc265c8fac2fe9ad2893b629468ce8ede6eddd84740706"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b23d1372e744910662330b3e904de43af8b708adc0f01b9a3fa79fffc30c0f22"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b28de3ac04445d69bfc5e6996bc630e275ee98b86559e90e468fc18ec6f58274"
    sha256 cellar: :any,                 x86_64_linux:      "67a549639c85807e1aaca3cf5e641ce862171909a8192e38bf5ad5acdb9d9900"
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
