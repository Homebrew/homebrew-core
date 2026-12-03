class Hcloud < Formula
  desc "Command-line interface for Hetzner Cloud"
  homepage "https://github.com/hetznercloud/cli"
  url "https://github.com/hetznercloud/cli/archive/refs/tags/v1.72.1.tar.gz"
  sha256 "cd56db106a191759d0c5dd0c5c6896b5dd80b7ee4582ed7939c36588bb600585"
  license "MIT"
  head "https://github.com/hetznercloud/cli.git", branch: "main"

  bottle do
    manifest_sha256 "99bd87a791440cdba2a5a0c97c7058f29ee86b884b9126a1f8b43990b515cbef"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4f06f433e1cc4dd0d7edf84ed3a91c6ef18cbaa11f9cfa0c082ba053ba4b9f7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f92f73c2c4e3287d597d2d9b3ce215430df0f2c8450c0a7061ff00d446edbe92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e77ab024b99b61624191d624015cb6e5d8a5c1a201e70e3d0ffc9e3ede5bf125"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9f3375c81067648347c7faae8626dea0d4b14670bb310eb26e6266bf27d2d2f5"
    sha256 cellar: :any,                 x86_64_linux:      "210fc0e7af224fd905d8a35ab410b42dd11771f7a5d78f7d1bd7e8013e50626e"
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
