class Rea < Formula
  desc "Reverse engineering CLI and MCP server for agents"
  homepage "https://github.com/morluto/rea"
  url "https://registry.npmjs.org/rea-agents/-/rea-agents-7.2.0.tgz"
  sha256 "1c49ea2df2187a1dcb80add4a271cc981293d9cb99184128dce89607957d93f8"
  license "MIT"

  bottle do
    manifest_sha256 "1436488e7dbf33cfb9af4f1fdc55309e5bdaa02f6eb4723fbc4ee68413905239"
    sha256 cellar: :any,                 arm64_golden_gate: "d7ea7c2aec4b42833682243c86392f63fea062be8fd5870f5e6dcfa542930e86"
    sha256 cellar: :any,                 arm64_tahoe:       "d7ea7c2aec4b42833682243c86392f63fea062be8fd5870f5e6dcfa542930e86"
    sha256 cellar: :any,                 arm64_sequoia:     "d7ea7c2aec4b42833682243c86392f63fea062be8fd5870f5e6dcfa542930e86"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "04a8484d65a44147f55651999ca8d5e0d929e36e4e0770dd00c46bc66b09e1d1"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8a0298aa09380524b11506d97265a3f40d15c4b1ff465b6e81022e0c37e3a589"
  end

  depends_on "node"

  uses_from_macos "sqlite" => :test

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    node_modules = libexec/"lib/node_modules/rea-agents/node_modules"
    os = OS.mac? ? "darwin" : "linux"
    arch = Hardware::CPU.arm? ? "arm64" : "x64"

    rm_r node_modules/"frida/test"
    node_modules.glob("@lydell/*").each do |dir|
      dirname = dir.basename.to_s
      rm_r dir if dirname != "node-pty" || dirname != "node-pty-#{os}-#{arch}"
    end

    rm_r libexec/"lib/node_modules/rea-agents/native/windows"

    gnu = "-gnu" if OS.linux?
    mv node_modules/"@napi-rs/lzma/node_modules/@napi-rs/lzma-linux-x64-gnu", node_modules/"@napi-rs"
    node_modules.glob("@napi-rs/*").each do |dir|
      dirname = dir.basename.to_s
      next if ["lzma", "lzma-#{os}-#{arch}#{gnu}"].include?(dirname)

      rm_r dir
    end
  end

  test do
    create = <<~SQL
      CREATE TABLE greetings (message TEXT);
      INSERT INTO greetings VALUES ('hello world');
    SQL
    pipe_output("sqlite3 test.db", create, 0)
    output = shell_output("#{bin}/rea inspect-sqlite-database #{testpath}/test.db " \
                          "--table greetings --worker-timeout-ms 90000 --json")
    assert_match "hello world", output
  end
end
