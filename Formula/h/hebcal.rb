class Hebcal < Formula
  desc "Perpetual Jewish calendar for the command-line"
  homepage "https://hebcal.github.io/"
  url "https://github.com/hebcal/hebcal/archive/refs/tags/v5.20.1.tar.gz"
  sha256 "b2d0f232be50e7b71e7ef8114ce95f6f1ffafd39faa0971846421312e7c92573"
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

  # Add missing vendored file, remove in next release
  patch do
    url "https://github.com/hebcal/hebcal/commit/d7e9a1e1061f09b742c4e63436f1382589c530e7.patch?full_index=1"
    sha256 "28ff881224ae77e5ff1f9d83d525c4a50b739aa4033bc4b73b23389a300d0a74"
    type :backport
  end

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
