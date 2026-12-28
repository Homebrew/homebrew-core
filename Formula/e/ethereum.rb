class Ethereum < Formula
  desc "Official Go implementation of the Ethereum protocol"
  homepage "https://geth.ethereum.org/"
  url "https://github.com/ethereum/go-ethereum/archive/refs/tags/v1.17.12.tar.gz"
  sha256 "250a92761097c82f183c1663d2c65656a13445b8e444dcbd0933db29f7c39896"
  license "LGPL-3.0-or-later"
  head "https://github.com/ethereum/go-ethereum.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "9c33e6f8db0c1a6bcb6d97340aa7cc3fa85fdd8e59710ba2d53133c695f6fa57"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "36899221d05a12e35ffb37433f7737a28f53ed09d2a43693eea122f8bb0b5c5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40ed37bf7e5ae62c6ff48f4e93915200ddaf02763bca9c254065ac9eff090705"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1db1c2bfdec8858c6f18bfead60e8a68af0b7b867693d1d074e8dc711d0122e5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dac7f9ef417c6b464f7e97da399bdc724f67394d437e0ddfd3cc514b5ac4fd98"
    sha256 cellar: :any,                 x86_64_linux:      "62bb461f0ec496163602a38ef8a0efaaf13eb892d70e02f817b865bb36ecabad"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    # Force superenv to use -O0 to fix "cgo-dwarf-inference:2:8: error:
    # enumerator value for '__cgo_enum__0' is not an integer constant".
    # See discussion in https://github.com/Homebrew/brew/issues/14763.
    ENV.O0 if OS.linux?

    ldflags = %W[
      -X github.com/ethereum/go-ethereum/internal/build/env.GitCommitFlag=#{tap.user}
      -X github.com/ethereum/go-ethereum/internal/build/env.GitTagFlag=v#{version}
      -X github.com/ethereum/go-ethereum/internal/build/env.BuildnumFlag=#{tap.user}
    ]
    (buildpath/"cmd").each_child(false) do |cmd|
      next if %w[keeper utils].include? cmd.basename.to_s

      system "go", "build", *std_go_args(ldflags:, output: bin/cmd), "./cmd/#{cmd}"
    end
  end

  test do
    (testpath/"genesis.json").write <<~JSON
      {
        "config": {
          "homesteadBlock": 10
        },
        "nonce": "0",
        "difficulty": "0x20000",
        "mixhash": "0x00000000000000000000000000000000000000647572616c65787365646c6578",
        "coinbase": "0x0000000000000000000000000000000000000000",
        "timestamp": "0x00",
        "parentHash": "0x0000000000000000000000000000000000000000000000000000000000000000",
        "extraData": "0x",
        "gasLimit": "0x2FEFD8",
        "alloc": {}
      }
    JSON

    system bin/"geth", "--datadir", "testchain", "init", "genesis.json"
    assert_path_exists testpath/"testchain/geth/chaindata/000002.log"
    assert_path_exists testpath/"testchain/geth/nodekey"
    assert_path_exists testpath/"testchain/geth/LOCK"
  end
end
