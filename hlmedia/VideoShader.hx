package hlmedia;

import hlmedia.types.VideoColorRange;
import hlmedia.types.VideoColorSpace;

/**
	Converts uploaded YUV video textures to RGB output.
**/
class VideoShader extends hxsl.Shader {
	static var SRC = {
		@param var yTexture:Sampler2D;
		@param var uTexture:Sampler2D;
		@param var vTexture:Sampler2D;
		@param var uvTexture:Sampler2D;
		@param var useRGBA:Bool;
		@param var useNV12:Bool;
		@param var fullRange:Bool;
		@param var yuvCoefficients:Vec4;
		var calculatedUV:Vec2;
		var pixelColor:Vec4;
		function fragment() {
			if (!useRGBA) {
				var y = yTexture.get(calculatedUV).r;
				var u = 0.0;
				var v = 0.0;
				if (useNV12) {
					var uv = uvTexture.get(calculatedUV);
					u = uv.r;
					v = uv.g;
				} else {
					u = uTexture.get(calculatedUV).r;
					v = vTexture.get(calculatedUV).r;
				}

				var yy = y;
				if (!fullRange)
					yy = (y - 0.0625) * 1.16438356;
				u -= 0.5;
				v -= 0.5;

				var r = yy + yuvCoefficients.x * v;
				var g = yy + yuvCoefficients.y * u + yuvCoefficients.z * v;
				var b = yy + yuvCoefficients.w * u;
				pixelColor *= vec4(r, g, b, 1.0);
			}
		}
	}

	/**
		Color conversion matrix used for YUV to RGB output.
	**/
	public var colorSpace(default, set):VideoColorSpace = BT709;

	/**
		Input value range used by decoded video planes.
	**/
	public var colorRange(default, set):VideoColorRange = Limited;

	/**
		Creates a shader configured for BT.709 limited-range video.
	**/
	public function new() {
		super();
		this.colorSpace = BT709;
		this.colorRange = Limited;
	}

	@:noCompletion
	private function set_colorSpace(value:VideoColorSpace):VideoColorSpace {
		colorSpace = value;

		// pass coefficients directly to avoid integer bit casts on GLSL 1.50
		switch value {
			case BT601: yuvCoefficients.set(1.4020, -0.3441, -0.7141, 1.7720);
			case BT709: yuvCoefficients.set(1.5748, -0.1873, -0.4681, 1.8556);
			case BT2020: yuvCoefficients.set(1.4746, -0.164553, -0.571353, 1.8814);
		}

		return value;
	}

	@:noCompletion
	private function set_colorRange(value:VideoColorRange):VideoColorRange {
		colorRange = value;
		fullRange = value == Full;
		return value;
	}
}
