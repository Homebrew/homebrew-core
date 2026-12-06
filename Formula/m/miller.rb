class Miller < Formula
  desc "Like sed, awk, cut, join & sort for name-indexed data such as CSV"
  homepage "https://github.com/johnkerl/miller"
  url "https://github.com/johnkerl/miller/releases/download/v6.24.0/miller-6.24.0.tar.gz"
  sha256 "708dccaf6f4772f497888e2a1646fa337231aeaf0f922e6a5d7faf78bd504b60"
  license "BSD-2-Clause"
  head "https://github.com/johnkerl/miller.git", branch: "main"

  bottle do
    manifest_sha256 "e406fb62b1b564cb9ce05ac5885a7ad3170cd2cd6154cf5574950107e9f62345"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26b52d13203396fc2ee3a600dbdb391bf4b2aff5d42d9555028c338be6c83560"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b34b60bbc6d514f706235b074e32ec81dc688e1dbf53bbb261ebfda34263e57a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6b870425dd244c593bd192ad1924ee20ecc9aed23267e976b8e6918403c0355e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "491aa13304a3f46c1f8e99d8abf95f5d3b58f832f77003244f700c2016cfd99a"
    sha256 cellar: :any,                 x86_64_linux:      "5fadfda70fd2cc149bf290b7adf6c22208c6208aebba24d96261c7bec4d71fa4"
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
