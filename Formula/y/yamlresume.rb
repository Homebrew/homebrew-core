class Yamlresume < Formula
  desc "Resumes as code in YAML"
  homepage "https://github.com/yamlresume/yamlresume"
  url "https://registry.npmjs.org/yamlresume/-/yamlresume-0.18.2.tgz"
  sha256 "496c68bdda81cc12e88e35cf675ac9e91eb307e3a228574ee46c8fe6b8af5a3d"
  license "MIT"

  bottle do
    manifest_sha256 "b01cf5613f4ad8e858cde74cc300765c944597e44b1ab8b05ad5353f07fa4dba"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e5dc46b0d50e0532ff8cfcd5ce9b9f6d06901db3b4cc5c21766f63cff9657f24"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "37c78cf20053c6122013d912dea6e82141d2afe870dd1f22878c0076ffa6d79f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f89217bf46648a5900632ac1749d25ba5e2b16f1211b5bca5cd4ea72593d7c8f"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0f5916937990bd1beb68500a08c69b8e3ef66e9ef444865e5876d3b5fe223809"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "0f5916937990bd1beb68500a08c69b8e3ef66e9ef444865e5876d3b5fe223809"
  end

  depends_on "node"

  on_linux do
    depends_on "fontconfig" # for font-list to run fc-list
  end

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    return unless OS.mac?

    # Replace prebuilt binary by compiling based on upstream build script:
    # https://github.com/oldj/node-font-list/blob/master/scripts/build-darwin.sh
    cd libexec/"lib/node_modules/yamlresume/node_modules/font-list/libs/darwin" do
      rm("fontlist")
      system ENV.cc, "fontlist.m", "-framework", "AppKit", "-framework", "Foundation", "-o", "fontlist"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/yamlresume --version")

    system bin/"yamlresume", "new"
    assert_match "YAMLResume provides a builtin schema", (testpath/"resume.yml").read

    output = shell_output("#{bin}/yamlresume validate resume.yml")
    assert_match "Resume validation passed", output
  end
end
