class Cloudcosttree < Formula
  desc "Estimate AWS infrastructure costs in a hierarchical tree before you apply"
  homepage "https://cloudcosttree.com"
  # version is inferred from the release URL below (redundant to also set it
  # explicitly, per `brew audit`). :cannot_represent is Homebrew's own
  # documented way to mark a license no single SPDX id describes: the
  # official binary is the Apache-2.0 open-source core plus proprietary
  # CloudCostTree Roots features; see
  # https://github.com/rulssss/cloudcosttree/blob/main/LICENSE
  license :cannot_represent

  on_macos do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.32/cloudcosttree-darwin-arm64"
      sha256 "db0f045cdf0660e0301b8b7d003c40101d47af9adefae7b7fb4f09755e8908b3"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.32/cloudcosttree-darwin-amd64"
      sha256 "7917677bfd82589a9b5e58d3696c495fe187c6d4fa5655aabfd0c7a307f1bed4"
    end
  end

  on_linux do
    if Hardware::CPU.arm?
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.32/cloudcosttree-linux-arm64"
      sha256 "6195186b3675ad9a5b789f0d0dc312f8befce309a6f23cd123f5b635dcf32642"
    else
      url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.32/cloudcosttree-linux-amd64"
      sha256 "f30f6ede98305168344c8c6bd639595fe542cb17f9fdc42b9418ef507a6d05a2"
    end
  end

  # The bundled price catalog (see the main repo's README: "data/prices.json
  # travels with it, so a plain analyze/tree/diff run needs no AWS account").
  # Installed at bin/data/prices.json, alongside the binary -- DefaultPricesPath
  # (pkg/cost/catalog.go) checks <dir of the running executable>/data/prices.json
  # as its second-priority lookup, and Go's os.Executable() resolves through
  # Homebrew's opt/bin symlink to the real Cellar path, confirmed by testing
  # this exact layout locally before publishing. `brew audit` flags this as
  # "non-executable file in bin" -- a deliberate exception, not an oversight:
  # moving prices.json to the "correct" pkgshare location would mean the
  # binary can't find it without a wrapper script or an explicit --prices
  # flag on every invocation, defeating the whole "just works out of the
  # box" point of bundling it. This is a personal tap, not a homebrew-core
  # submission, so this style warning doesn't block anything.
  resource "prices" do
    url "https://github.com/rulssss/cloudcosttree/releases/download/v0.2.32/prices.json"
    sha256 "d07b7c4fc928c517fe70244e0d56b9221a27fd957d8c601b8c5792a3407a4083"
  end

  def install
    bin.install Dir["cloudcosttree-*"].first => "cloudcosttree"
    resource("prices").stage do
      (bin/"data").install "prices.json"
    end
  end

  test do
    system "#{bin}/cloudcosttree", "--help"
  end
end
