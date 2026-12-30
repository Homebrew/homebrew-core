class Hebcal < Formula
  desc "Perpetual Jewish calendar for the command-line"
  homepage "https://hebcal.github.io/"
  url "https://github.com/hebcal/hebcal/archive/refs/tags/v5.20.2.tar.gz"
  sha256 "2b5751bf70f61a99c5c0c7cf45dc07347b4f32c30098cea940979a22a3abbeef"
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
