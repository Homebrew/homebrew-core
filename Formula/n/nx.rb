class Nx < Formula
  desc "Smart, Fast and Extensible Build System"
  homepage "https://nx.dev"
  url "https://registry.npmjs.org/nx/-/nx-24.2.1.tgz"
  sha256 "ab1a6f590c71a445752e7ad38309d742bc0366356e80dd0b2b895fff1385f1a4"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "ee0d832ce3f8ff57b9082767065a20f065695fe94584df4182ca7b53567c16a7"
    sha256 cellar: :any,                 arm64_golden_gate: "520f88dfa4aea8a90f2397921201e046a7324a6357fa31040184ad139fe00305"
    sha256 cellar: :any,                 arm64_tahoe:       "520f88dfa4aea8a90f2397921201e046a7324a6357fa31040184ad139fe00305"
    sha256 cellar: :any,                 arm64_sequoia:     "520f88dfa4aea8a90f2397921201e046a7324a6357fa31040184ad139fe00305"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "1f841d009c3cc7e7fb25160c6f32931f013ff1a9d9847c52e566ffa5b618f39c"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3f5adaf39865c8b1e6f350cc30e57d3facb287405165f33c765a747e4f2eba48"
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
