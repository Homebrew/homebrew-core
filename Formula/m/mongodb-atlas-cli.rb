class MongodbAtlasCli < Formula
  desc "Atlas CLI enables you to manage your MongoDB Atlas"
  homepage "https://www.mongodb.com/docs/atlas/cli/stable/"
  url "https://github.com/mongodb/mongodb-atlas-cli/archive/refs/tags/v1.60.3.tar.gz"
  sha256 "3b464f085c545623d726a61827f4df11e9426a2cefcd988c2c4ca2d84fa11177"
  license "Apache-2.0"
  head "https://github.com/mongodb/mongodb-atlas-cli.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "13674cc78faa75d4a03bfb0bb24d04d22750626a4ffa5788c440e8aa93ade2bf"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4e841d7f30871e3ecd1a6aa49cd3e82eb58c05dad4b393a8f8c7279debb39044"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d020b926958b44dee735cd5af9903f9bb3f5e0c6fd30b585b2a60253ba2f9512"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1878e537c9ebd30705246d3925c84f2f745da22c34cde7a64f296cf783fb8301"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "00fe4a0af39379b39608767023f7fb93096aac1c0f30eba317f06a0f8ed546e0"
    sha256 cellar: :any,                 x86_64_linux:      "463b77f7ee3a153fbac9984e0f2380f68ae70da8412f5ff43fc9bba52f8a8320"
  end

  depends_on "go" => :build
  depends_on "mongosh"

  conflicts_with "atlas", "nim", because: "both install `atlas` executable"

  # `test do` block expects an `unauthorized` error from cloud.mongodb.com
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["ATLAS_VERSION"] = version.to_s
    ENV["MCLI_GIT_SHA"] = "homebrew-release"

    system "make", "build"
    bin.install "bin/atlas"

    generate_completions_from_executable(bin/"atlas", shell_parameter_format: :cobra)
  end

  test do
    assert_match "atlascli version: #{version}", shell_output("#{bin}/atlas --version")
    assert_match "Error: unauthorized", shell_output("#{bin}/atlas projects ls 2>&1", 1)
    assert_match "PROFILE NAME", shell_output("#{bin}/atlas config ls")
  end
end
