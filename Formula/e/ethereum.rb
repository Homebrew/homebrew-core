class Ethereum < Formula
  desc "Official Go implementation of the Ethereum protocol"
  homepage "https://geth.ethereum.org/"
  url "https://github.com/ethereum/go-ethereum/archive/refs/tags/v1.17.11.tar.gz"
  sha256 "01e6eca1495911838b4af64ba99facfa0245206d5c4e61425c5189178ad53610"
  license "LGPL-3.0-or-later"
  head "https://github.com/ethereum/go-ethereum.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "da2877922c65f682ecd69a63d3148d3f38894af0cc5436631938416e206d79b9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "60108ce4e59a30a035b5bb7441671d336833bb5bed97d1db1fae1ac9608a7c1e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e5adbbfea4ef790a83403dfcac57c43832a80fd8d18a4e35d2ac98a9e85938b3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e3370bbe71c7a636a7925e7871056a33e9d2ccabe54c6a9223b74d5837a99b4e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f8238db8efbac63cb9824b2c171fcfe5ce1daced2f45b444acb3643f3d782298"
    sha256 cellar: :any,                 x86_64_linux:      "b513a3cc5ac40d1c50adab054fcf856c4f52abec727b44dbdae788db75d5b663"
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
