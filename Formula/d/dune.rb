class Dune < Formula
  desc "Composable build system for OCaml"
  homepage "https://dune.build/"
  url "https://github.com/ocaml/dune/releases/download/3.26.0/dune-3.26.0.tbz"
  sha256 "f842dbd9df5378f4b901de4ee9893a1d293eac32f06d1c674f90808ef990cd69"
  license "MIT"
  compatibility_version 1
  head "https://github.com/ocaml/dune.git", branch: "main"

  bottle do
    manifest_sha256 "4341dffee689588a58f1dda0d6253af1d0967b26e0e2aaedccd791e42f0e5a27"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "83eb175a095ea527c8d51b1514dc33d6cec8a16cd69ba825516c6ff0a19c8d87"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "60e4a66fec52ccd7cb51b8039ee9edea0784e7fe19aa24b1014aecda351e86b9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6e4e2a85248583750dd5a54c3697077e61ad8f1dbc1b1a5b065b6ef728c57d07"
    sha256 cellar: :any,                 arm64_linux:       "4f9204e77ff74862e7f21d6c2d0f61cdc75c01155139ab6d0e0c9c05728b0f4d"
    sha256 cellar: :any,                 x86_64_linux:      "b428a417b1d8bdfc122fc4c66cbed82266e95d19d8f1f4f3b302c06f0c8bd0a8"
  end

  depends_on "ocaml" => [:build, :test]

  deny_network_access!

  def install
    system "make", "release"
    system "make", "PREFIX=#{prefix}", "install"
    share.install prefix/"man"
    elisp.install Dir[share/"emacs/site-lisp/*"]
  end

  test do
    contents = "bar"
    target_fname = "foo.txt"
    (testpath/"dune").write("(rule (with-stdout-to #{target_fname} (echo #{contents})))")
    system bin/"dune", "build", "foo.txt", "--root", "."
    output = File.read(testpath/"_build/default/#{target_fname}")
    assert_match contents, output
  end
end
