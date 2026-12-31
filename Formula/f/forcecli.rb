class Forcecli < Formula
  desc "Command-line interface to Force.com"
  homepage "https://force-cli.herokuapp.com/"
  url "https://github.com/ForceCLI/force/archive/refs/tags/v1.23.0.tar.gz"
  sha256 "427dae75180534cd5e29c33c7ff58bef6629e1ed140d69a7b508a739734bd06d"
  license "MIT"
  head "https://github.com/ForceCLI/force.git", branch: "master"

  bottle do
    manifest_sha256 "1c9cad937b87a9d78e72f68cee915555c84be265a0da4eda2e920844ca9e1d75"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6e157d54de6f1d603b19b95efc037b8814a9320d8a4a4613fd5d57fc34b4d9f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6e157d54de6f1d603b19b95efc037b8814a9320d8a4a4613fd5d57fc34b4d9f9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6e157d54de6f1d603b19b95efc037b8814a9320d8a4a4613fd5d57fc34b4d9f9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bb7e24a9bc89c7e4472016283d13e531438eceb3223bf23d2a2ca192119cc310"
    sha256 cellar: :any,                 x86_64_linux:      "c644a865a23ee18a79273750d9607ae951400789d68d8bf6b82aee85490cd57d"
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
