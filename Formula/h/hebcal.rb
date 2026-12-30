class Hebcal < Formula
  desc "Perpetual Jewish calendar for the command-line"
  homepage "https://hebcal.github.io/"
  url "https://github.com/hebcal/hebcal/archive/refs/tags/v5.20.2.tar.gz"
  sha256 "2b5751bf70f61a99c5c0c7cf45dc07347b4f32c30098cea940979a22a3abbeef"
  license "GPL-2.0-or-later"
  head "https://github.com/hebcal/hebcal.git", branch: "main"

  bottle do
    manifest_sha256 "b2395608391adc00c4e1c63fee4ed02cd807f2bc636dd7b10381eba881a1d338"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "50685b14c58717947b208e0b7a09973b71da42065b920f6346552b8be70de267"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "50685b14c58717947b208e0b7a09973b71da42065b920f6346552b8be70de267"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "50685b14c58717947b208e0b7a09973b71da42065b920f6346552b8be70de267"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "25cb4ecea5da4f70786140867dfc79c4cee2ce10b7d195a87f86c8ecee96b7e0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "e0e4a43b83ae752e3ff4ba40687f63a8e6bc54f7c531a1695a48689773f0fe90"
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
