class Kissat < Formula
  desc "Bare metal SAT solver"
  homepage "https://github.com/arminbiere/kissat"
  url "https://github.com/arminbiere/kissat/archive/refs/tags/rel-4.0.5.tar.gz"
  sha256 "85c90b2d66572a24b3e2a9e88b65de321c5aa2104f9af2e5b5ec028f458bb057"
  license "MIT"

  livecheck do
    url :stable
    regex(/^rel[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1035630a2b5023f5f4a731713128206ccb76e5030eee7e5647edf19879237d57"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e1bda81d0083460929ed3c969fd39433370da55089e19a947a3dbcc43b45922"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66e769ac477236a2dfacc3c1c990d92301a51ea932deece6994779ff77cbc8ea"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b8413d4f6d502c21b78e0c57594de6cdb991bdda85f6a595224aa0450c545956"
    sha256 cellar: :any,                 arm64_linux:       "e1733c29b76fe5c4e422481de5e731d0ce8dcb30b94d552f814a8f7505c49aab"
    sha256 cellar: :any,                 x86_64_linux:      "e511888692b0541d5115c2c8d16d4938aedbee9f6a575dc67c06f1c1ea66913f"
  end

  deny_network_access!

  def install
    system "./configure"
    system "make"

    # This should be changed to `make install` if upstream adds an install target.
    # See: https://github.com/arminbiere/kissat/issues/62
    bin.install "build/kissat"

    pkgshare.install "test"
  end

  test do
    cp pkgshare/"test/cnf/xor0.cnf", testpath
    output = shell_output("#{bin}/kissat xor0.cnf", 10)
    assert_match "SATISFIABLE", output
  end
end
