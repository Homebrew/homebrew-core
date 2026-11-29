class Gogcli < Formula
  desc "Google Suite CLI"
  homepage "https://gogcli.sh"
  url "https://github.com/openclaw/gogcli/archive/refs/tags/v0.48.2.tar.gz"
  sha256 "fdefc2d810c5d581536cdae8645b8870156ea710c7bde9bfc91220e5853d85b7"
  license "MIT"
  head "https://github.com/openclaw/gogcli.git", branch: "main"

  bottle do
    manifest_sha256 "4d39cf0ef90c155438b83ab368d8f044695bfa397f39200afc6c0e1ea1cbb7a5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9621f12f68b02d4dd21efc63aa61c2ced14c70fb027daae66e164fccf90dac4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6b53fd84c57871a2fd7f9d15aab6de6c214516695b43705614a17cbd4210d968"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8cb752366648665baa8d921c4422f8c535fccc567c8b4557a41a49efbf04102e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7eb74396d3e691b908f37c755d2edccd412aec8c1b5f9873f864a0a1f7d5bca3"
    sha256 cellar: :any,                 x86_64_linux:      "a9aa3bc21ea9174b01a705a8a1133227593ed2de35593afec03225b21da0321c"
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
