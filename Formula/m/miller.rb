class Miller < Formula
  desc "Like sed, awk, cut, join & sort for name-indexed data such as CSV"
  homepage "https://github.com/johnkerl/miller"
  url "https://github.com/johnkerl/miller/releases/download/v6.25.0/miller-6.25.0.tar.gz"
  sha256 "5b99a70cec396189c90b3dd7bf5b123fa3c52253b8a7cb78f2f868981996cca5"
  license "BSD-2-Clause"
  head "https://github.com/johnkerl/miller.git", branch: "main"

  bottle do
    manifest_sha256 "2dfcf8b06dbdd4574bf6a3e0d8a67b4dd2cc8476ab88c746d6c23477423282a0"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "81a7fb7ad12c97651ab475d9b223b5edba66d66262897292f06231e91b392f3a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a89d0f62773e92d56862791a40502f8a6eb0af48b0a931d6c27ee3fc4e556358"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7202091aec6337458d07e7947e51a9291acd3c39080827b3edca168c217e735b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "27f369c4b5d55b0ab031e32aa6686639808702c043867a6bce01e7acec548fa6"
    sha256 cellar: :any,                 x86_64_linux:      "4e935f841f10417855c5c51079a404ba447d8a79bf280ed1e53df08560f894a3"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "./configure", "--prefix=#{prefix}"
    system "make"
    system "make", "install"
  end

  test do
    (testpath/"test.csv").write <<~CSV
      a,b,c
      1,2,3
      4,5,6
    CSV
    output = pipe_output("#{bin}/mlr --csvlite cut -f a test.csv")
    assert_match "a\n1\n4\n", output
  end
end
