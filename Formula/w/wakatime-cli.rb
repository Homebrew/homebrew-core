class WakatimeCli < Formula
  desc "Command-line interface to the WakaTime api"
  homepage "https://wakatime.com/"
  url "https://github.com/wakatime/wakatime-cli.git",
      tag:      "v2.28.5",
      revision: "a1e72ec8bf42f034949be29e826982d8ff775b58"
  license "BSD-3-Clause"
  version_scheme 1

  bottle do
    manifest_sha256 "fc73c811b9580db1930ebdeecf11d2d8242e5e29608ada80e1f023e04ca5132e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4294e435996cdd12a65b596aec96a4d7a0e22d30a0d32dfe77ccba2a2c03161c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4294e435996cdd12a65b596aec96a4d7a0e22d30a0d32dfe77ccba2a2c03161c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4294e435996cdd12a65b596aec96a4d7a0e22d30a0d32dfe77ccba2a2c03161c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "aea59a2e939d9f0cef78cdbc906cb2b7168e5f030d0b6e284cfe055dc4bc424e"
    sha256 cellar: :any,                 x86_64_linux:      "71808eb5c69c4781acfb2ddd5a1d11fbb80c74a6aa10f3dde905ff02d720d33b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    arch = Hardware::CPU.intel? ? "amd64" : Hardware::CPU.arch.to_s
    ldflags = %W[
      -X github.com/wakatime/wakatime-cli/pkg/version.Arch=#{arch}
      -X github.com/wakatime/wakatime-cli/pkg/version.BuildDate=#{time.iso8601}
      -X github.com/wakatime/wakatime-cli/pkg/version.Commit=#{Utils.git_head(length: 7)}
      -X github.com/wakatime/wakatime-cli/pkg/version.OS=#{OS.kernel_name.downcase}
      -X github.com/wakatime/wakatime-cli/pkg/version.Version=v#{version}
    ]
    system "go", "build", *std_go_args(ldflags:)
    generate_completions_from_executable(bin/"wakatime-cli", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/wakatime-cli --help 2>&1")
    assert_match "Command line interface used by all WakaTime text editor plugins", output
  end
end
