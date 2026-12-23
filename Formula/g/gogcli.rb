class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.50.1.tar.gz"
  sha256 "a939dd0d09a033e2ac40dd817813c2fb6830012f2475880dae9115e1c4c44d35"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "74187e0f9925b432140e77652bba04cd760701dc36f0269f45f53c7554eafc06"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1ea12bf20ae7c368c4f3e627ec3912ae56194be4de855ff5ee9b69b410219ba1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0b9081964b11b82b87056152968b0ecc3b79716dda4efef4c87dfd71a4b01095"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe23a4484d91678f1187e06eed1dd911cccced4d75373adfbf832b4ec828db2f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3677e7335790a4b6d15d485d1f6b7046b09671231697f3b1897483c647e72393"
    sha256 cellar: :any,                 x86_64_linux:      "f123da52fdac4c09d798ee5f96e6d5387adfdc0c2d9313b3c87b0a6ea113afaf"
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
