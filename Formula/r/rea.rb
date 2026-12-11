class Rea < Formula
  desc "Reverse engineering CLI and MCP server for agents"
  homepage "https://github.com/morluto/rea"
  url "https://registry.npmjs.org/rea-agents/-/rea-agents-7.1.0.tgz"
  sha256 "a5df17c007fd6a85072a368c9b944f57699185909cdeee690d0ba274cbebf439"
  license "MIT"

  bottle do
    manifest_sha256 "c9e0d6555ab593694518761861acf4115cc6147caa307ed9c931c76ed95db134"
    sha256 cellar: :any,                 arm64_golden_gate: "ff430c0f117bb89682cdf6b3a7b4bb8427bc45390fdf6f8cdaaa3a0f4466f58d"
    sha256 cellar: :any,                 arm64_tahoe:       "ff430c0f117bb89682cdf6b3a7b4bb8427bc45390fdf6f8cdaaa3a0f4466f58d"
    sha256 cellar: :any,                 arm64_sequoia:     "ff430c0f117bb89682cdf6b3a7b4bb8427bc45390fdf6f8cdaaa3a0f4466f58d"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "291f855cbbb1a5417f9d39bcbe2fadb8d14fd3ac6c07c7a2801024f29f73add0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "75e33ab9bd0506b3fc4908240bdae2def9acc37be6db4ce8bbd5749e6e5e1d79"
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
