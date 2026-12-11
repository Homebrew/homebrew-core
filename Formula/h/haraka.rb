class Haraka < Formula
  desc "Fast, highly extensible, and event driven SMTP server"
  homepage "https://haraka.github.io/"
  url "https://registry.npmjs.org/Haraka/-/Haraka-3.5.3.tgz"
  sha256 "ef85d9bee4cb8d675d309ec6ff219de2432ee9c29cc43cae234af2aacaf58c28"
  license "MIT"

  bottle do
    manifest_sha256 "7a90546a5474ef824d12953e466c0dd3bb4c40d50c2c6975698af935f9fd9ada"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3e043de34018ad481f779ee12a7efa20f4041f9823d96c241ed64ffd67202c39"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c252dc6960f9816bb7f4a4915291a16297fd0ac1d2f4442802d16f024829e747"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4aa0b8a3e20b0161fdbfd75e46ea2ad0561608c8b70ac7f58870b7cfad331ec9"
    sha256 cellar: :any,                 arm64_linux:       "f099a03fa7d45d3bcb8ef497af982883f32ffeb0355d0debd96af46c806822b6"
    sha256 cellar: :any,                 x86_64_linux:      "835f30354095e876012bf153ebebaae8500eb144556dabdf259dfa35d7f63df8"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    cd libexec/"lib/node_modules/Haraka/node_modules/haraka-plugin-syslog" do
      rm_r "prebuilds"
      system "npm", "run", "build"
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/haraka --version")

    system bin/"haraka", "--install", testpath/"config"
    assert_path_exists testpath/"config/README"

    output = shell_output("#{bin}/haraka --list")
    assert_match "plugins/auth", output
  end
end
