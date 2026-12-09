class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.0.1.tgz"
  sha256 "e1367bfa3a7fe658df9c120962b7814157b60040eb8e970c9d2d7f47f0a2e1a7"
  license "Apache-2.0"

  livecheck do
    url "https://registry.npmjs.org/balena-cli/latest"
    strategy :json do |json|
      json["version"]
    end
  end

  bottle do
    manifest_sha256 "cd8e851401864065debeac577a2a62b6794fab4b8bc43a031674301df98edacb"
    sha256 cellar: :any, arm64_golden_gate: "d3f77f3ccc18f84f4c43dbfb6455255951343816a478da4f2e131312aeee166d"
    sha256 cellar: :any, arm64_tahoe:       "d3f77f3ccc18f84f4c43dbfb6455255951343816a478da4f2e131312aeee166d"
    sha256 cellar: :any, arm64_sequoia:     "d3f77f3ccc18f84f4c43dbfb6455255951343816a478da4f2e131312aeee166d"
    sha256 cellar: :any, arm64_linux:       "c01281fe4af59ead37cac95a04fc20981bc343acd98922d361480957a9d8250a"
    sha256 cellar: :any, x86_64_linux:      "4c0521b29aff7a0b27c61a262aedaa44f5bfa76857c6248ebe1559306909928e"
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
