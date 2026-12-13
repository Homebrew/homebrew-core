class Hebcal < Formula
  desc "Perpetual Jewish calendar for the command-line"
  homepage "https://hebcal.github.io/"
  url "https://github.com/hebcal/hebcal/archive/refs/tags/v5.19.0.tar.gz"
  sha256 "9e87a0a81c3a55a3153d83da7a72b9c9fadd11654aef7bab0f3b608cd07e096d"
  license "GPL-2.0-or-later"
  head "https://github.com/hebcal/hebcal.git", branch: "main"

  bottle do
    manifest_sha256 "a151e87c40608988d814dd5c8717920147384fa15af30109209f5482786ec655"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f359f6b5a3501488e66765d524aaedd5fc18bf28a9a097be8496dbc17df65594"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f359f6b5a3501488e66765d524aaedd5fc18bf28a9a097be8496dbc17df65594"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f359f6b5a3501488e66765d524aaedd5fc18bf28a9a097be8496dbc17df65594"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "95f775163319ce49468d0e0734c036d33c94a229c06970f13345789ae4e5806b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a4158ec9585d5b034a281130057d53ddc152615648c5c7365831375b830fbc88"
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
