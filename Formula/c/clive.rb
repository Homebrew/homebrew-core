class Clive < Formula
  desc "Automates terminal operations"
  homepage "https://github.com/koki-develop/clive"
  url "https://github.com/koki-develop/clive/archive/refs/tags/v0.12.18.tar.gz"
  sha256 "9bd82d738d36e1198959ffbf31fa7525f17e9210aca5005774729dcece03d026"
  license "MIT"
  head "https://github.com/koki-develop/clive.git", branch: "main"

  bottle do
    manifest_sha256 "4d53e88384e2ae571f8e6785ccba295a1a5a02972c653ef70572730dfaa43836"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1fe8b55904d62546deff31606ab76a73a26bb662cec35a492a83640a062166f7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1fe8b55904d62546deff31606ab76a73a26bb662cec35a492a83640a062166f7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1fe8b55904d62546deff31606ab76a73a26bb662cec35a492a83640a062166f7"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "40f01ac507b7dc24c4d47d4d2cce8211ecdf048a07ff62d194f1fc48898fcb97"
    sha256 cellar: :any,                 x86_64_linux:      "39ea7d5fb448cb517878c5473fc3b724a0ab6fdc355eed9ea2a925e58cc149c2"
  end

  depends_on "go" => :build
  depends_on "ttyd"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/koki-develop/clive/cmd.version=v#{version}")
    generate_completions_from_executable(bin/"clive", shell_parameter_format: :cobra)
  end

  test do
    system bin/"clive", "init"
    assert_path_exists testpath/"clive.yml"

    system bin/"clive", "validate"
    assert_match version.to_s, shell_output("#{bin}/clive --version")
  end
end
