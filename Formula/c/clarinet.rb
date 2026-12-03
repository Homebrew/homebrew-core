class Clarinet < Formula
  desc "Command-line tool and runtime for the Clarity smart contract language"
  homepage "https://stackslabs.com/"
  url "https://github.com/stx-labs/clarinet/archive/refs/tags/v4.2.0.tar.gz"
  sha256 "fb7216dd2a353c2fd7e2ffa43100de8c9aa311b0e2858a3f3f13d01bacd3d266"
  license "GPL-3.0-only"
  version_scheme 1
  head "https://github.com/stx-labs/clarinet.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "b91c997b9c9f07536b713bebd2cbf6530c3404e6c788556b526de247f25c76c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d64c928f10507d8889a907e823d1f08d7af89bd8d7080847fbaee813bd366907"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1708425672204a9859b44566cf737156bd6f1a159dc69143e90c77c13664e0f3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d26d199e1d6321e9c26e3dd6a5ab1d7d99b2532ec1efab5f51a12459df83d6df"
    sha256 cellar: :any,                 arm64_linux:       "264d09b95a5e7270baae430aa416eb2287bdeb2cf1428019c23c5d3c97af10d6"
    sha256 cellar: :any,                 x86_64_linux:      "df9772f5fe73e3be4ad7a26b21d23f9c9d14f5fff0dd2967ede2ece09b11816c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "components/clarinet-cli")
  end

  test do
    pipe_output("#{bin}/clarinet new test-project", "n\n")
    assert_match "name = \"test-project\"", (testpath/"test-project/Clarinet.toml").read
    system bin/"clarinet", "check", "--manifest-path", "test-project/Clarinet.toml"
  end
end
