class Tfmcp < Formula
  desc "Terraform Model Context Protocol (MCP) Tool"
  homepage "https://github.com/nwiizo/tfmcp"
  url "https://github.com/nwiizo/tfmcp/archive/refs/tags/v0.3.0.tar.gz"
  sha256 "fced10a94d11bc0e5794497204783b7a2cf438d0d764ad00ddd2ea91d6e62ffc"
  license "MIT"
  head "https://github.com/nwiizo/tfmcp.git", branch: "main"

  bottle do
    manifest_sha256 "4d0e9b04f88302e52f7d2f40b3663dd07e5d3be84416b2e760216cf8ea96802b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40e9872ef26b293daddbc0858333a0d2167df26898378a7ed15aacb26569c8a6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "baa8a72023a029822df4b12ecfdc470a87dd01166ddaa989ad0697e5ba9d0300"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b1ce527e26ad4046d7c471e7ed1489d602f52469b5c9d2ac95b71a3345f793c8"
    sha256 cellar: :any,                 arm64_linux:       "6d2bb34682be8f8fffd8e38734a04e00f36711c89104f0124f180e9cea9d7ee6"
    sha256 cellar: :any,                 x86_64_linux:      "9922da857e06d0a03b4d9202c6509f20b830fa7be32d8e4241477c99808bb61d"
  end

  depends_on "rust" => :build
  depends_on "opentofu" => :test

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tfmcp --version")

    ENV["TERRAFORM_BINARY_NAME"] = "tofu"

    output = shell_output("#{bin}/tfmcp analyze 2>&1")
    assert_match "Terraform analysis complete", output
    assert_match "Hello from tfmcp!", (testpath/"main.tf").read
  end
end
