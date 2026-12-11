class CfTerraforming < Formula
  desc "CLI to facilitate terraforming your existing Cloudflare resources"
  homepage "https://github.com/cloudflare/cf-terraforming"
  url "https://github.com/cloudflare/cf-terraforming/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "b493ab98a730ff6e9a26fd382411d3b177956d3a60f749e7c540d622a1adbf5b"
  license "MPL-2.0"
  head "https://github.com/cloudflare/cf-terraforming.git", branch: "master"

  bottle do
    manifest_sha256 "e3d62ee8c1b8a8c123fb449323d0408718d5656bc811a6682f5739ac464e3f9b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "940d5621db5f59bffc4cd3be8ea7b7e0be311e5b1f6134358a97807c71706ed7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "940d5621db5f59bffc4cd3be8ea7b7e0be311e5b1f6134358a97807c71706ed7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "940d5621db5f59bffc4cd3be8ea7b7e0be311e5b1f6134358a97807c71706ed7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f069e9056188dda75421dd51f040ce362b1a1f4800b0ba1ff61156d5cbb77e6c"
    sha256 cellar: :any,                 x86_64_linux:      "2e251883c582cc763295999205eb8768d363f0313e8e092b1c932c0e2c15a961"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    proj = "github.com/cloudflare/cf-terraforming"
    ldflags = "-X #{proj}/internal/app/cf-terraforming/cmd.versionString=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/cf-terraforming"

    generate_completions_from_executable(bin/"cf-terraforming", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cf-terraforming version")
    output = shell_output("#{bin}/cf-terraforming generate --token dummy 2>&1", 1)
    assert_match "you must define a resource type to generate", output
  end
end
