class Forcecli < Formula
  desc "Command-line interface to Force.com"
  homepage "https://force-cli.herokuapp.com/"
  url "https://github.com/ForceCLI/force/archive/refs/tags/v1.21.0.tar.gz"
  sha256 "09bf4cebd470a135353d17a23b2350b5739c4289557c1c000249cbefeee05184"
  license "MIT"
  head "https://github.com/ForceCLI/force.git", branch: "master"

  bottle do
    manifest_sha256 "d6d2922f60768941e3caacee6bf9761a1598fa587a33915d54aa23f54d0a6b45"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "be8bf9c037ab1353bec4931e86c39bb763e3482a12302c379e0d513b550f2ce3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "be8bf9c037ab1353bec4931e86c39bb763e3482a12302c379e0d513b550f2ce3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "be8bf9c037ab1353bec4931e86c39bb763e3482a12302c379e0d513b550f2ce3"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dc0539cfa958146730e35a8de8f028aafaa6a398c25423bcfaaff1e7395c767c"
    sha256 cellar: :any,                 x86_64_linux:      "e23dbf45574515241d25ed22701c59dd439728fc393ddb283aeb7920982ccc5a"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"force")

    generate_completions_from_executable(bin/"force", shell_parameter_format: :cobra)
  end

  test do
    assert_match "ERROR: Please login before running this command.",
                 shell_output("#{bin}/force active 2>&1", 1)
  end
end
