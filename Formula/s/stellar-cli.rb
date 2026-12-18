class StellarCli < Formula
  desc "Stellar command-line tool for interacting with the Stellar network"
  homepage "https://developers.stellar.org"
  url "https://static.crates.io/crates/stellar-cli/stellar-cli-30.1.0.crate"
  sha256 "8cc7dbaffc7ad5a63865c27700c99c03191452a44bee06763a445d52bea86379"
  license "Apache-2.0"
  head "https://github.com/stellar/stellar-cli.git", branch: "main"

  bottle do
    manifest_sha256 "32f23ccfdea5b5db2d98e6dbc622db3a649cff5af452a42e8e55c702edebd928"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "62826dc1e570cb4cc9c45b7b39d42f217ae0ccb860dd331b7785dffa7915711e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1c040d492b64abf4ead9a67cebe2a0827e3ac68a83f5bbbcf87efefbbf03a75e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61e3f3e758b0943354c275477a43b855e060b1e6bbac0d57004b88fbf31af901"
    sha256 cellar: :any,                 arm64_linux:       "1c70f0ff11fb8f5721e397eaedff35b9714689a2a1c9ac2632334f9603d086e2"
    sha256 cellar: :any,                 x86_64_linux:      "4de2fe32928fcd6c01f5d19b329aa30221c80e668a4266f2f150493a73fe36e9"
  end

  depends_on "rust" => :build

  on_linux do
    depends_on "pkgconf" => :build
    depends_on "dbus"
    depends_on "systemd" # for libudev
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--bin=stellar", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/stellar version")
    assert_match "TransactionEnvelope", shell_output("#{bin}/stellar xdr types list")
  end
end
