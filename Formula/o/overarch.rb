class Overarch < Formula
  desc "Data driven description of software architecture"
  homepage "https://github.com/soulspace-org/overarch"
  url "https://github.com/soulspace-org/overarch/releases/download/v0.44.0/overarch.jar"
  sha256 "d229d1aeed53004c25229d886ae30c94c476904fa88500ea2e516b5268d3e877"
  license "EPL-1.0"

  bottle do
    manifest_sha256 "fa619544953c3512d3d6d4f1ff405aa5d0db513cb2c0c4ff6560ad8191befdc9"
    sha256 cellar: :any_skip_relocation, all: "3d092859cb5a0f3f1e43726ba3ce95b2f1926920ac5c7aa402dffbcdec71aa23"
  end

  head do
    url "https://github.com/soulspace-org/overarch.git", branch: "main"
    depends_on "leiningen" => :build
  end

  depends_on "openjdk"

  deny_network_access!

  def fetch
    return unless build.head?

    system "lein", "deps"
  end

  def install
    if build.head?
      system "lein", "-o", "uberjar"
      jar = "target/overarch.jar"
    else
      jar = "overarch.jar"
    end

    libexec.install jar
    bin.write_jar_script libexec/"overarch.jar", "overarch"
  end

  test do
    (testpath/"test.edn").write <<~CLOJURE
      \#{
        {:el :person
         :id :test-customer}
        {:el :system
         :id :test-system}
        {:el :rel
         :id :customer-uses-system
         :from :test-customer
         :to :test-system}
        {:el :context-view
         :id :test-context-view
         :ct [
              {:ref :test-customer}
              {:ref :test-system}
              {:ref :customer-uses-system}]}
        {:el :container-view
         :id :test-container-view
         :ct [
              {:ref :test-customer}
              {:ref :test-system}
              {:ref :customer-uses-system}]}}
    CLOJURE
    expected = <<~CLOJURE.chomp
      Model Warnings:
      {:build-problems (),
       :unresolved-refs-in-views (),
       :unresolved-refs-in-relations ()}
      Model Information:
      {:nodes-by-type-count {:person 1, :system 1},
       :nodes-count 2,
       :views-by-type-count {:container-view 1, :context-view 1},
       :relations-by-type-count {:rel 1},
       :views-count 2,
       :elements-by-namespace-count {nil 3},
       :relations-count 1,
       :synthetic-count {:normal 3},
       :external-count {:internal 3}}
    CLOJURE
    assert_equal expected, shell_output("#{bin}/overarch --model-dir=#{testpath} --model-info").chomp
  end
end
