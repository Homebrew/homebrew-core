class Yamlresume < Formula
  desc "Resumes as code in YAML"
  homepage "https://github.com/yamlresume/yamlresume"
  url "https://registry.npmjs.org/yamlresume/-/yamlresume-0.20.0.tgz"
  sha256 "d4304eb17e2c409bd01940b975670831dee3690258f0302f15ed84e3889e5a69"
  license "MIT"

  bottle do
    manifest_sha256 "bb517277f0d146b4fdc9bd6045d52e029faa8451db72fa7a2f9c90fdbb232b88"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd0ce9e1a6938c1fa9562f1b3c77b1fb3c75d36294f1455f8304da224f5adba7"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fbb45b910fa55721d2bcf1fef7256c0911b6e89ef662faeb2fe3ad87c959f6e4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "45edada50dd05d443315de8abde04b3dae24728c928a764947e1fa94d9432788"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "01b536d570e54e48ab0692d120a44201a9475c65f2d1dcb5a6d85e98450a0b29"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "01b536d570e54e48ab0692d120a44201a9475c65f2d1dcb5a6d85e98450a0b29"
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
