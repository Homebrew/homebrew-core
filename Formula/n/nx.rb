class Nx < Formula
  desc "Smart, Fast and Extensible Build System"
  homepage "https://nx.dev"
  url "https://registry.npmjs.org/nx/-/nx-24.2.1.tgz"
  sha256 "ab1a6f590c71a445752e7ad38309d742bc0366356e80dd0b2b895fff1385f1a4"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "2efdfbdb6dfa870b7b36e959bf16c87b34bf2bf16acf5055373d7d82e87aea76"
    sha256 cellar: :any,                 arm64_golden_gate: "c3f6c557f9ff50a97007f110d7cd9dce45ff0802a6361d7a58239adb7e36dcce"
    sha256 cellar: :any,                 arm64_tahoe:       "c3f6c557f9ff50a97007f110d7cd9dce45ff0802a6361d7a58239adb7e36dcce"
    sha256 cellar: :any,                 arm64_sequoia:     "c3f6c557f9ff50a97007f110d7cd9dce45ff0802a6361d7a58239adb7e36dcce"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "9ddcbe066cbb31257d70829e9a72ac12acb81d933c19457010c2115aaf979ae7"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "48735a362ef6bff366d5161d2e6906887dc0f0c8b03e5d88e840669e3f30ed23"
  end

  depends_on "node"

  preserve_rpath

  allow_network_access! [:build, :test]

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")

    return unless OS.mac?

    # Keep only the native slice and a short dylib ID, as the header has no room for a relocated one.
    fstrace = libexec.glob("lib/node_modules/nx/node_modules/@nx/nx-darwin-*/fstrace.darwin.dylib").fetch(0)
    deuniversalize_machos fstrace
    change_dylib_id fstrace, "@rpath/#{fstrace.basename}"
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
