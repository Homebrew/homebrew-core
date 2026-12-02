class VultrCli < Formula
  desc "Command-line tool for Vultr services"
  homepage "https://github.com/vultr/vultr-cli"
  url "https://github.com/vultr/vultr-cli/archive/refs/tags/v3.12.0.tar.gz"
  sha256 "de56ebe5d5b33a43e3199449e48d2f86910d183e1c61fb77bb924280552fb9a1"
  license "Apache-2.0"
  head "https://github.com/vultr/vultr-cli.git", branch: "master"

  bottle do
    manifest_sha256 "29b1035b5884690f5d72143e1e7c8d46cdea7c24de979e030505af03192e5cfc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3a0d98b78a22a720a873689422f40479e70113d10f8bbc9e959d30fa4176a9d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a0d98b78a22a720a873689422f40479e70113d10f8bbc9e959d30fa4176a9d5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3a0d98b78a22a720a873689422f40479e70113d10f8bbc9e959d30fa4176a9d5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "64704b02b943ab57fdbc1c5b484d0011b8e603d334341bc1424d236e5e20690f"
    sha256 cellar: :any,                 x86_64_linux:      "2b7c2c2800be366756f30d445e4f25d9f9b7d8a0c946af1b9d80bc97a846d396"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    generate_completions_from_executable(bin/"vultr-cli", shell_parameter_format: :cobra)

    # TODO: consider deprecating old name and then remove after a couple releases
    bin.install_symlink "vultr-cli" => "vultr"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vultr-cli version")
    assert_match "Custom", shell_output("#{bin}/vultr-cli os list")
    assert_match "-F __start_vultr-cli",
                 shell_output("bash -c \"source #{bash_completion}/vultr-cli && complete -p vultr-cli\"")
  end
end
