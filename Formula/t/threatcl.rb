class Threatcl < Formula
  desc "Documenting your Threat Models with HCL"
  homepage "https://github.com/threatcl/threatcl"
  url "https://github.com/threatcl/threatcl/archive/refs/tags/v0.6.16.tar.gz"
  sha256 "dd6675704ecff339aa8521d1071df5601dbffb200297c07eefa5bc37e2e151ad"
  license "MIT"
  head "https://github.com/threatcl/threatcl.git", branch: "main"

  bottle do
    manifest_sha256 "212e78cfad42a33a6dd5feb88d3570f79d232f6c75f99f3888b11b94a5b91aab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0d5f3165368b71fe10bf20c96184f59efb6bc7ed319afef0cf269b3c5100afd9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0d5f3165368b71fe10bf20c96184f59efb6bc7ed319afef0cf269b3c5100afd9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d5f3165368b71fe10bf20c96184f59efb6bc7ed319afef0cf269b3c5100afd9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "60c83e88007a8c0835108d570f37e07bcb1128cb3b6b9c53718c06bd95b964f6"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "38990142e0e6a5fb60656d5e3b8f3640fdb6b1c9f513792f9b6605213110aa6e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "0"

    ldflags = "-X github.com/threatcl/threatcl/version.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/threatcl"

    pkgshare.install "examples"
  end

  test do
    # Other examples remote-import files that need `allow_remote_imports`
    cp pkgshare/"examples/tm1.hcl", testpath

    assert_match "Tower of London", shell_output("#{bin}/threatcl list #{testpath}/tm1.hcl")
    assert_match "Validated 2 threatmodels", shell_output("#{bin}/threatcl validate #{testpath}/tm1.hcl")
    assert_match version.to_s, shell_output("#{bin}/threatcl --version 2>&1")
  end
end
