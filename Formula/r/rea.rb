class Rea < Formula
  desc "Reverse engineering CLI and MCP server for agents"
  homepage "https://github.com/morluto/rea"
  url "https://registry.npmjs.org/rea-agents/-/rea-agents-7.0.0.tgz"
  sha256 "a416261db3116c5c2b8c6696562d12477afd76dc0ff33fb75a5a46284355d5ea"
  license "MIT"

  bottle do
    manifest_sha256 "179642057724179b9267fbfa0fcb5fb24db9da74a90df6e7166adb4a9828a7ea"
    sha256 cellar: :any,                 arm64_golden_gate: "3e7963ea09f024870a431d6c8e0aa1246c81d50af2bcba119b7f70b23240425e"
    sha256 cellar: :any,                 arm64_tahoe:       "3e7963ea09f024870a431d6c8e0aa1246c81d50af2bcba119b7f70b23240425e"
    sha256 cellar: :any,                 arm64_sequoia:     "3e7963ea09f024870a431d6c8e0aa1246c81d50af2bcba119b7f70b23240425e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1e19c62c25f42e3889f2c7fe251b3a9ef113f3ecb4c64b3201ed63ae844ba031"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dc80ed5456886ad9be691508e612d51ce253a9febcaf789af0a348a83ff7ecb9"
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
