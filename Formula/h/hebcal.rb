class Hebcal < Formula
  desc "Perpetual Jewish calendar for the command-line"
  homepage "https://hebcal.github.io/"
  url "https://github.com/hebcal/hebcal/archive/refs/tags/v5.20.0.tar.gz"
  sha256 "332e1a4891c5be9297fe385a38969837b004cad0eefc4d8b01f2139aaa64e2ec"
  license "GPL-2.0-or-later"
  head "https://github.com/hebcal/hebcal.git", branch: "main"

  bottle do
    manifest_sha256 "f237620c6cdc40c4e016aa990b1f33bfa33c56776e080cf49eed789cd04666ce"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f35bf9264b8ee9d1f678413f19ae523773f56002476c9463ca3c921ff15e3323"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f35bf9264b8ee9d1f678413f19ae523773f56002476c9463ca3c921ff15e3323"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f35bf9264b8ee9d1f678413f19ae523773f56002476c9463ca3c921ff15e3323"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c8cc01d1f15641e433816e02e64c049b6465f4bda3ff835b488259f79181bc79"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0f3736360ffc99afebd5db464d5349a85acfbe424f2c985348dd4b80b600bf6d"
  end

  depends_on "go" => :build

  deny_network_access!

  def install
    # populate DEFAULT_CITY variable
    system "make", "dcity.go", "man"
    system "go", "build", *std_go_args
    man1.install "hebcal.1"
  end

  test do
    output = shell_output("#{bin}/hebcal 01 01 2020").chomp
    assert_equal output, "1/1/2020 4th of Tevet, 5780"
  end
end
