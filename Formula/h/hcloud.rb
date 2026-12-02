class Hcloud < Formula
  desc "Command-line interface for Hetzner Cloud"
  homepage "https://github.com/hetznercloud/cli"
  url "https://github.com/hetznercloud/cli/archive/refs/tags/v1.72.0.tar.gz"
  sha256 "5f76317d46f1bf70d6452fb3dc9a94fdce34b70364dc19a8438112071f40b13c"
  license "MIT"
  head "https://github.com/hetznercloud/cli.git", branch: "main"

  bottle do
    manifest_sha256 "b5488acde9bab48b9ff8903b73e4c5e6ef9dab217b73bcc20224518c985d830a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fe3f646a306d22f1f276309d525576d97ea540bc51e2ab889643c7aca5a2569e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e744599197288ccb0fad08467b94006359e30a69c0f3cb807855d638f53739ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b6df6931cf1fb852c6b5cb95356dc8a0fa5fb8046601069e8bc8ac5996612a3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e8ca8ce4b9038b17fb4bca512cd77fcdebc179c8a755b1d51081b5c0c1b26efa"
    sha256 cellar: :any,                 x86_64_linux:      "c1cf9a955170566865c8cd73987b8072c942b2e8584cd4382056dce959bdeb40"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/hetznercloud/cli/internal/version.version=v#{version}
      -X github.com/hetznercloud/cli/internal/version.versionPrerelease=
    ]
    system "go", "build", *std_go_args(ldflags:), "./cmd/hcloud"

    generate_completions_from_executable(bin/"hcloud", shell_parameter_format: :cobra)
  end

  test do
    config_path = testpath/".config/hcloud/cli.toml"
    ENV["HCLOUD_CONFIG"] = config_path
    assert_match "", shell_output("#{bin}/hcloud context active")
    config_path.write <<~EOS
      active_context = "test"
      [[contexts]]
      name = "test"
      token = "foobar"
    EOS
    assert_match "test", shell_output("#{bin}/hcloud context list")
    assert_match "test", shell_output("#{bin}/hcloud context active")
    assert_match "hcloud v#{version}", shell_output("#{bin}/hcloud version")
  end
end
