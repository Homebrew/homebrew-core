class Recur < Formula
  desc "Retry a command with exponential backoff and jitter"
  homepage "https://github.com/dbohdan/recur"
  url "https://github.com/dbohdan/recur/archive/refs/tags/v3.4.0.tar.gz"
  sha256 "4203dc039d860ba8597d897da5988d1d3d553f99a0428a28704e485409819719"
  license "MIT"

  bottle do
    manifest_sha256 "b2bbf76d06a588561d41ae216c5942761edcc16e06a6750a3262279aaffbb23a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5c822db3312e6500b3a97192204f585b16382f724a3126e5b47fadbc2495d7e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b5c822db3312e6500b3a97192204f585b16382f724a3126e5b47fadbc2495d7e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5c822db3312e6500b3a97192204f585b16382f724a3126e5b47fadbc2495d7e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f645e110a9f92b1e0ca8fda5e30a1317fa93d96d0b3f850e03e446d4e4df1650"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "35a53d4464b2d935a2c6bdf788246f17dfaaab6f7530d12c2184303f0f7c0bbd"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    output = shell_output("#{bin}/recur -c 'attempt == 3' sh -c 'echo $RECUR_ATTEMPT'")
    assert_equal "1\n2\n3\n", output
  end
end
