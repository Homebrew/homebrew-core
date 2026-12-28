class GatsbyCli < Formula
  desc "Gatsby command-line interface"
  homepage "https://www.gatsbyjs.com/docs/reference/gatsby-cli/"
  url "https://registry.npmjs.org/gatsby-cli/-/gatsby-cli-5.16.1.tgz"
  sha256 "bd513cd81320e5d3d6815d7ea78ab4856b6aa36127760131af595493408cf72d"
  license "MIT"

  bottle do
    manifest_sha256 "8f986793aa98f09082ffb473e772d281fbbe487b634a3cd12e27a9ee1d7101ca"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "76207b5596a06add49a993a5219189f939e3dbdf76e9664169f7021241bb143c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "76207b5596a06add49a993a5219189f939e3dbdf76e9664169f7021241bb143c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "76207b5596a06add49a993a5219189f939e3dbdf76e9664169f7021241bb143c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9e5c3ee9e4e9c036362204d6560a39fba70a4d70574756b08043434692c5a1a2"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dbfab4ab8ed91c984293caa64a74f48fa33e871ec383ba27d9efe3654ea94765"
  end

  depends_on "node"

  on_linux do
    depends_on "xsel"
  end

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink Dir[libexec/"bin/*"]

    # Remove incompatible pre-built binaries
    node_modules = libexec/"lib/node_modules/#{name}/node_modules"
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    if OS.linux?
      %w[@lmdb/lmdb @msgpackr-extract/msgpackr-extract].each do |mod|
        node_modules.glob("#{mod}-linux-#{arch}/*.musl.node")
                    .map(&:unlink)
                    .empty? && raise("Unable to find #{mod} musl library to delete.")
      end
    end
  end

  test do
    # Workaround for https://github.com/nodejs/node-addon-api/issues/1007
    ENV.append "CXXFLAGS", "-std=c++17" if OS.linux?

    system bin/"gatsby", "new", "hello-world", "https://github.com/gatsbyjs/gatsby-starter-hello-world"
    assert_path_exists testpath/"hello-world/package.json", "package.json was not cloned"
  end
end
