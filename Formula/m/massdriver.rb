class Massdriver < Formula
  desc "Manage applications and infrastructure on Massdriver Cloud"
  homepage "https://www.massdriver.cloud/"
  url "https://github.com/massdriver-cloud/mass/archive/refs/tags/2.7.1.tar.gz"
  sha256 "6775496fd75130e88afa0c660636aabf23497a85bc54eae006ceab13aeb9f047"
  license "Apache-2.0"
  head "https://github.com/massdriver-cloud/mass.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "ff5e19ba01f2d97c5c05f37628a7b3dce241b0b529f7a6e1595911a92f57b36b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83bcdd98c02c805c8f3f863d67abcad36c8bfe3be28b92b1d1ecc7638e5b184f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "83bcdd98c02c805c8f3f863d67abcad36c8bfe3be28b92b1d1ecc7638e5b184f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "83bcdd98c02c805c8f3f863d67abcad36c8bfe3be28b92b1d1ecc7638e5b184f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9bc408e55017a6f19c9abf7a229d141d0ed1db14f986bc3e2dc02e1c9884402c"
    sha256 cellar: :any,                 x86_64_linux:      "a1f765a55100ad9e5a8ceab676fba57297997f8a25577cce9e17fc30db9b72cb"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X github.com/massdriver-cloud/mass/internal/version.version=#{version}
      -X github.com/massdriver-cloud/mass/internal/version.gitSHA=#{tap.user}
    ]
    system "go", "build", *std_go_args(ldflags:, output: bin/"mass")

    generate_completions_from_executable(bin/"mass", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mass version")

    ENV["MASSDRIVER_ORGANIZATION_ID"] = "homebrew"
    ENV["MASSDRIVER_API_KEY"] = "test"
    output = shell_output("#{bin}/mass bundle build 2>&1", 1)
    assert_match "Error: open massdriver.yaml: no such file or directory", output
  end
end
