class Hebcal < Formula
  desc "Perpetual Jewish calendar for the command-line"
  homepage "https://hebcal.github.io/"
  url "https://github.com/hebcal/hebcal/archive/refs/tags/v5.20.1.tar.gz"
  sha256 "b2d0f232be50e7b71e7ef8114ce95f6f1ffafd39faa0971846421312e7c92573"
  license "GPL-2.0-or-later"
  head "https://github.com/hebcal/hebcal.git", branch: "main"

  bottle do
    manifest_sha256 "d98d1786e81aa338618e9e6ad678335252f1000cfa2ceaa94af5ba2190fa7d58"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ef40d0577ff2b413d3fc6b5255bb829d03ebc43ebae86e5bc16c8b31f049957"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8ef40d0577ff2b413d3fc6b5255bb829d03ebc43ebae86e5bc16c8b31f049957"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ef40d0577ff2b413d3fc6b5255bb829d03ebc43ebae86e5bc16c8b31f049957"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9c6a69f51f403b6a499d003e876754d1a54bc147b13e48b141cfe0a5db06f1ba"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d09a9b057174fe0091d05bb8ab535de5550349ceef5aa000670784d4248b0ff4"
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
