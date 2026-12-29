module icp.dithering.randomditherer;

import icp.dithering.pditherer;
import cereslib.math;
import cereslib.conv;
import cereslib.algorythm;
import cereslib.properties;
import std.meta : AliasSeq;
import std.random;
import std.parallelism : parallel;
import std.range : iota;

/// Using random to dither the image
public final class RandomDitherer(TPalette) : ProjectedDitherer!TPalette if(is(TPalette : IPalette))
{    
    private alias cpmin = cereslib.properties.min;
    private alias cpmax = cereslib.properties.max;

    private @cpmin!float(0) @cpmax!float(float.infinity) float spreading_ = 0.5f;

    mixin MakeGetter!spreading_;
    mixin MakeSetter!spreading_;

    public @property float spreading() => spreading_;
    public @property void spreading(float value)
    {
        if(value == float.nan || value == float.infinity  || value == -float.infinity)
        {
            throw new Exception("Random ditherer got non-finite value!");
        }

        spreading_ = value;
    }

    /// Dither an image.
    /// Params:
    /// sourceImage = the original not quantized image
    /// palette = the palette of colors
    /// colors = the handles of palette's colors
    /// Returns: quantized and dithered image
    protected override Image dither(const Image sourceImage, TPalette palette, Color[] colors, float[] positions)
    {
        Image result = new Image(sourceImage.resolution);
        
        immutable float offset = palette.get.findMeanDistance!(Color, (left, right) => euclidDistance(left, right))() * spreading_;
        foreach(y; iota(0, result.resolution[1]).parallel())
        foreach(x; iota(0, result.resolution[0]).parallel())
        {
            immutable sourceColor = sourceImage[x, y];
            immutable float threshold = (uniform01() * 2 - 1);

            /*
                What's going on here?
                These 3 lines literally say "multiply sourceColor by offset * (threshold - 0.5f)" (0.5f is a magic number)  
                but ubyte[3] * float is float[3] so we have to convert it back to ubyte[3] with clamping
            */
            enum magicOffset = 0.5f;
            float[3] fuckTypes = sourceColor.rgb[] + offset * (threshold - magicOffset);
            immutable ubyte[3] colorVector = fuckTypes.toStaticArray!(float, ubyte);
            immutable newColor = Color(colorVector);

            immutable resultColor = palette.getClosestOnPalette(newColor);
            result[x, y] = resultColor;
        }

        return result;
    }

    /// Find a pair of two most different colors in the whole slice
    /// Params:
    ///   colors = the colors slice
    /// Returns: two most different colors
    private static Color[2] findMostDifferent(Color[] colors) pure
    {
        return[findColorWithLeastChannelsSum(colors), findColorWithGreatestChannelsSum(colors)];
    }
}