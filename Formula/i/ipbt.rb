class Ipbt < Formula
  desc "Program for recording a UNIX terminal session"
  homepage "https://www.chiark.greenend.org.uk/~sgtatham/ipbt/"
  url "https://www.chiark.greenend.org.uk/~sgtatham/ipbt/ipbt-20261203.cdc0540.tar.gz"
  version "20261203.cdc0540"
  sha256 "2974fb657e4c1b7c5da7bcfe7621e93d615efbc6dd9fb2b03349b9451e38000c"
  license "MIT"

  livecheck do
    url :homepage
    regex(/href=.*?ipbt[._-]v?((\d+(?:\.\d+)*)([._-][\da-z]+)?)\.t/i)
  end

  bottle do
    manifest_sha256 "188daa249de414814dd182323aac8db4d5b402bfcf8de53352c71870979806f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "97929dc8ae812d2132d70dc36b0d51b00cebcdce0849178dc3a40bbdfe7bf1b4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a93a47ca5d6f2081803edb3fc0a0188a34bcd2707a8e646eac5aec2db8a864de"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b3cc46a84802847a2e403a55ec5fc25de5f37eb7aa0355125c6ca2c025638562"
    sha256 cellar: :any,                 arm64_linux:       "1154399cae631d15f4ff1378910b4cd4d3d7d146bfc94160d8685ed9bbdcc6d9"
    sha256 cellar: :any,                 x86_64_linux:      "4494c2dbae8b9681dfb941694ebf59d5b4092f9fe083370bcb262f71ecfac85c"
  end

  depends_on "cmake" => :build

  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"ipbt"
  end
end
