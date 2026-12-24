class Droast < Formula
  desc "Opinionated Dockerfile linter"
  homepage "https://ewry.net/droast-dockerfile-linter/"
  url "https://github.com/immanuwell/dockerfile-roast/archive/refs/tags/1.10.0.tar.gz"
  sha256 "78e6128f029542e5609796d1539f1a451f9ccf39fb8a5023ccc0990f91407d79"
  license "MIT"

  bottle do
    manifest_sha256 "b16ee6da56fff33e38baf0ae4c3ecf3cda4bea0630028f67443fd3f1ff8ba49c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d54214d2810afddf5f6d9e3548181d01b6eb1a43aed010a51e5c205e5a37ac23"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a934d28d14311f7ddbf8934647d78fe7a93dc03e66cfb82e332216e664ab74bc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93dfdf100db7defc7ec806ef130ab367d733d7c43f309cbe1e4d03e55895852d"
    sha256 cellar: :any,                 arm64_linux:       "c1c254feda374cbd31b60b760b3de8df386249abbae839ece00164f9b97af14d"
    sha256 cellar: :any,                 x86_64_linux:      "b92587b017aa74652da785f69923fb1512736656713f2164eacbd7ec4b266fb3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"droast", "completion")
  end

  test do
    (testpath/"Dockerfile").write <<~DOCKERFILE
      FROM alpine:3
      ENTRYPOINT ["echo", "hi"]
      ENTRYPOINT ["echo", "bye"]
    DOCKERFILE
    output = shell_output("#{bin}/droast --no-roast --format compact #{testpath}/Dockerfile", 1)
    assert_match "DF039", output
  end
end
