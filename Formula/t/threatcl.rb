class Threatcl < Formula
  desc "Documenting your Threat Models with HCL"
  homepage "https://github.com/threatcl/threatcl"
  url "https://github.com/threatcl/threatcl/archive/refs/tags/v0.6.15.tar.gz"
  sha256 "4aec160fbfc0a1360230ebf7bd4f275bdef47b08db8711c7449139fbb00935a8"
  license "MIT"
  head "https://github.com/threatcl/threatcl.git", branch: "main"

  bottle do
    manifest_sha256 "e8d7482f81396af8538e56e89d7e48507a27515b1e56ecd115a477dbfe40678f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b38e4e9639979af878e5451c6b5f97613a35ef98cb55b178a86762e9c10cf25b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b38e4e9639979af878e5451c6b5f97613a35ef98cb55b178a86762e9c10cf25b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b38e4e9639979af878e5451c6b5f97613a35ef98cb55b178a86762e9c10cf25b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e1bcbacf1d3c155cfafd375ce381fee7586eaef96db4211a94f0cc53d3ab629"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "efc368dc445fbb0c1005d0e1ca00ac0451019108eff526a239090c70bf1a73e0"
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
