class Tfocus < Formula
  desc "Tool for selecting and executing terraform plan/apply on specific resources"
  homepage "https://github.com/nwiizo/tfocus"
  url "https://github.com/nwiizo/tfocus/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "5e0d59a00f9a2d2b37979765544fef26870f3b2a0ce2311742972f05334b1916"
  license "MIT"
  head "https://github.com/nwiizo/tfocus.git", branch: "main"

  bottle do
    manifest_sha256 "e9d3ae1dbc1c80d95090ee06c686f4cd84c561b38dd8619e5335c5e67e54dcd4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7fcc6dfe464e243f27265a4694e7285f2f1748e417e921bf04bbd2462ed5bf19"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "39e28e1b114e37ae07c2c38bf395fe2b8cc474b7b3ba37251650842db8ba64c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b4ecf485726f5c8ba8033526f8b8c4d2d11ad27579c38189e2530408d53f5f6e"
    sha256 cellar: :any,                 arm64_linux:       "56a79ca774d0513836cb582383704c75809029663c532f52fd676a56e1017da6"
    sha256 cellar: :any,                 x86_64_linux:      "b458f4dad4b14f7e6395112c7f8f6327586fc14e81178eb15c7a1dd50b98a67b"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/tfocus --version")

    output = shell_output("#{bin}/tfocus 2>&1", 1)
    assert_match "No Terraform files found in the current directory", output
  end
end
