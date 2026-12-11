class CfTerraforming < Formula
  desc "CLI to facilitate terraforming your existing Cloudflare resources"
  homepage "https://github.com/cloudflare/cf-terraforming"
  url "https://github.com/cloudflare/cf-terraforming/archive/refs/tags/v0.33.0.tar.gz"
  sha256 "503f95c36687d6a2b27956cb7baa8d35d4f3f9758d7272ab9903b667361b0fb5"
  license "MPL-2.0"
  head "https://github.com/cloudflare/cf-terraforming.git", branch: "master"

  bottle do
    manifest_sha256 "d8efda3a6817d4b2809d9a50192a47c4126faa6f82b1e01dd5fa941ffc0fc905"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ff5063660138354f8d6906ea5e43d635182b4e1eb7d024471a57ed30e2d9d918"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ff5063660138354f8d6906ea5e43d635182b4e1eb7d024471a57ed30e2d9d918"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ff5063660138354f8d6906ea5e43d635182b4e1eb7d024471a57ed30e2d9d918"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "3e354d2d07be83d172bead7922a6af0627d0fb368f0f8145e4abd6ca85ec9adc"
    sha256 cellar: :any,                 x86_64_linux:      "74bbf96eba18d60d74d26881cf8ac8509d54bdb59c3d7e9230d0cd0629834949"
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
