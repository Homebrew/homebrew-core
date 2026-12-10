class Nx < Formula
  desc "Smart, Fast and Extensible Build System"
  homepage "https://nx.dev"
  url "https://registry.npmjs.org/nx/-/nx-24.1.1.tgz"
  sha256 "7167f90e881990a4cf0ffe898e29937d43b1f0e0b69af0d2455f35a89aab2a40"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "ccf8dd2953beb9481106b7b41afe05905c0ae75be6ff730b95b415d074208728"
    sha256 cellar: :any,                 arm64_golden_gate: "c3f6c557f9ff50a97007f110d7cd9dce45ff0802a6361d7a58239adb7e36dcce"
    sha256 cellar: :any,                 arm64_tahoe:       "c3f6c557f9ff50a97007f110d7cd9dce45ff0802a6361d7a58239adb7e36dcce"
    sha256 cellar: :any,                 arm64_sequoia:     "c3f6c557f9ff50a97007f110d7cd9dce45ff0802a6361d7a58239adb7e36dcce"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9ddcbe066cbb31257d70829e9a72ac12acb81d933c19457010c2115aaf979ae7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "48735a362ef6bff366d5161d2e6906887dc0f0c8b03e5d88e840669e3f30ed23"
  end

  depends_on "node"

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    # Avoid daemon and plugin worker sockets in the test sandbox.
    ENV["NX_DAEMON"] = "false"
    ENV["NX_ISOLATE_PLUGINS"] = "false"

    (testpath/"package.json").write <<~JSON
      {
        "name": "@acme/repo",
        "version": "0.0.1",
        "scripts": {
          "test": "echo 'Tests passed'"
        }
      }
    JSON

    system bin/"nx", "init", "--no-interactive"
    assert_path_exists testpath/"nx.json"

    output = shell_output("#{bin}/nx test").gsub(/\e\[[0-9;]*m/, "")
    assert_match "Successfully ran target test for project @acme/repo", output
  end
end
