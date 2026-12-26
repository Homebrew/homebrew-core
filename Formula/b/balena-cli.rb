class BalenaCli < Formula
  desc "Command-line tool for interacting with the balenaCloud and balena API"
  homepage "https://docs.balena.io/reference/balena-cli/latest/"
  url "https://registry.npmjs.org/balena-cli/-/balena-cli-26.3.5.tgz"
  sha256 "4539885aaa712c611fc8ca3f86be67c53c9de89033d490213c4c016a157d5f05"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "3af5050efcc72677f871bf1cd64b1571080fa86a74c6a4dc654d5c4a63ccd347"
    sha256 cellar: :any, arm64_golden_gate: "7c59f0d953665954afaaaa3cb699547e5f6e2b2864e2a996fa6a7414ce4dd315"
    sha256 cellar: :any, arm64_tahoe:       "7c59f0d953665954afaaaa3cb699547e5f6e2b2864e2a996fa6a7414ce4dd315"
    sha256 cellar: :any, arm64_sequoia:     "7c59f0d953665954afaaaa3cb699547e5f6e2b2864e2a996fa6a7414ce4dd315"
    sha256 cellar: :any, arm64_linux:       "1299703781e381307e1a75081759a333e0061d251f1746ace4b1e81051055e26"
    sha256 cellar: :any, x86_64_linux:      "c0335c279687f92a3574ae1d6cb05d1e34b8ae60a7ac7004782774cdbcbd7414"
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
