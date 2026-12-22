class Skaffold < Formula
  desc "Easy and Repeatable Kubernetes Development"
  homepage "https://skaffold.dev/"
  url "https://github.com/GoogleContainerTools/skaffold.git",
      tag:      "v2.26.0",
      revision: "49887556a799369da5721cb7e2149de6a7f1cfb3"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/GoogleContainerTools/skaffold.git", branch: "main"

  bottle do
    manifest_sha256 "5a6d40479e56df9f2d6092fd8ead550b0a470e81df6716b84c84153123e6dba6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b4a2d76d3ff617759febeecd1a970f535b77ad2ba75126d40fba48b5b5567d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "897756c6e1d2150d9346fbdd1c6cc604d38f6ec90611db77f4dada0c94252d6d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ee432b261fe3a00c3dda529e74862bb0b8b05366f418421bfbf657dadba3608e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "5adac8849bc6cd0ce3eeddebb7a6a995bf421ca2bb3e5dad79887ef38e25b26f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b684a02cdc75adbe94452d543231343169a83bd33e21dd5d04a2d1b00f9dd5ca"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "make"
    bin.install "out/skaffold"
    generate_completions_from_executable(bin/"skaffold", "completion")
  end

  test do
    (testpath/"Dockerfile").write "FROM scratch"
    output = shell_output("#{bin}/skaffold init --analyze").chomp
    assert_equal '{"builders":[{"name":"Docker","payload":{"path":"Dockerfile"}}]}', output
  end
end
