class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.3.4.tgz"
  sha256 "9c12f15e43fe4b3818cf9b389cdd9b8a9b9ce9367cd5b35a91ab9db4e6d3f404"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "c5e1d6a75a7017b2b456535eeccb9d3f1e9d24f1e6a3d59ebbe1fd5fd32170ac"
    sha256 cellar: :any, arm64_golden_gate: "70da3eefb5eef629602145707334a59fdb868f692c717ad8eecd36ee313cb871"
    sha256 cellar: :any, arm64_tahoe:       "70da3eefb5eef629602145707334a59fdb868f692c717ad8eecd36ee313cb871"
    sha256 cellar: :any, arm64_sequoia:     "70da3eefb5eef629602145707334a59fdb868f692c717ad8eecd36ee313cb871"
    sha256 cellar: :any, arm64_linux:       "54b24da5f4518a54b1cdbf3a5253b91605be66f35e48d66a258a59be41a3c521"
    sha256 cellar: :any, x86_64_linux:      "d9692ee3c0c1a48b1aa4f5f3c34aee8b5a6cdb43d58281e33b7b3ee6d3c3c67e"
  end

  depends_on "go" => :build
  depends_on "node"

  on_linux do
    depends_on "libusb"
    depends_on "systemd" # for libudev
    depends_on "xz" # for liblzma
  end

  deny_network_access!

  def fetch
    Dir.mktmpdir do |tmpdir|
      system "npm", "install", *std_npm_args(prefix: tmpdir)
      compose_parser = "#{tmpdir}/lib/node_modules/balena-cli/node_modules/@balena/compose-parser/lib"
      system "go", "mod", "download", "-C", compose_parser
    end
  end

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    # Build dependency @balena/compose-parser from vendored Go source
    compose_parser = libexec/"lib/node_modules/balena-cli/node_modules/@balena/compose-parser"
    cd compose_parser do
      ENV["CGO_ENABLED"] = "0"
      system "go", "build", "-C", "lib", *std_go_args(output: "../bin/balena-compose-parser")
    end

    # Remove incompatible pre-built binaries
    os = OS.kernel_name.downcase
    modules = %w[
      bare-buffer
      bare-fs
      bare-os
      bare-path
      bare-url
      bcrypt
      lzma-native
      mountutils
      xxhash-addon
    ]
    arch = Hardware::CPU.intel? ? "x64" : Hardware::CPU.arch.to_s
    node_modules = libexec/"lib/node_modules/balena-cli/node_modules"
    node_modules.glob("{#{modules.join(",")}}/prebuilds/*")
                .each do |dir|
                  if dir.basename.to_s == "#{os}-#{arch}"
                    dir.glob("*.musl.node").each(&:unlink) if OS.linux?
                  else
                    rm_r(dir)
                  end
                end

    rm_r(node_modules/"usb") if OS.linux?

    # Replace universal binaries with native slices
    deuniversalize_machos
  end

  test do
    assert_match "Logging in to balena-cloud.com",
      shell_output("#{bin}/balena login --credentials --email johndoe@gmail.com --password secret 2>/dev/null", 1)
  end
end
