function [Jab,suffix] = CIECAM16_to_CAM16UCS(inp,prm,isd)
% Convert a structure of CIECAM16 values to an array of CAM16 colorspace values.
%
%%% Syntax %%%
%
%   Jab = CIECAM16_to_CAM16UCS(inp,prm)
%   Jab = CIECAM16_to_CAM16UCS(inp,prm,isd)
%
% If the output is to be used for calculating the euclidean color distance
% (i.e. deltaE) then set isd=true, so that J' values are divided by K_L.
%
%% Example %%
%
%   >> inp.J =  45.5991393088709;
%   >> inp.M =  48.3611283954690;
%   >> inp.h = 269.201402687906;
%   >> prm = CAM16UCS_parameters();
%   >> Jab = CIECAM16_to_CAM16UCS(inp,prm)
%   Jab =
%         58.7620   -0.4543   -32.5929
%
%% Input Arguments (**==default) %%
%
%   inp = ScalarStructure of CIECAM16 J, M, and h values.
%         The fields must have exactly the same size Nx1 or RxCx1.
%         The fields must be all double or all single. The fields encode:
%         J = Lightness
%         M = Colorfulness
%         h = Hue Angle
%   prm = ScalarStructure of parameters from the function CAM16UCS_PARAMETERS.
%   isd = true    -> scale J' for euclidean distance calculations (divide by K_L)
%       = false** -> return reference J' values (no scaling).
%
%% Output Arguments %%
%
%   Jab = NumericArray of CAM16 colorspace values J'a'b'.
%         Size Nx3 or RxCx3, the last dimension encodes the J'a'b' values.
%
%% Dependencies %%
%
% * MATLAB R2009b or later.
% * CAM16UCS_parameters.m from <https://github.com/DrosteEffect/CIECAM16>
%
% See also CAM16UCS_TO_CIECAM16 CAM16UCS_PARAMETERS
% CIECAM16_TO_CIEXYZ CAM16UCS_TO_SRGB

%% Input Wrangling %%
%
assert(isstruct(inp)&&isscalar(inp),...
	'SC:CIECAM16_to_CAM16UCS:inp:NotScalarStruct',...
	'1st input <inp> must be a scalar structure.')
assert(all(structfun(@isfloat,inp)),...
	'SC:CIECAM16_to_CAM16UCS:inp:FieldsAreNotFloat',...
	'1st input <inp> fields must be floating point arrays.')
assert(all(structfun(@isreal,inp)),...
	'SC:CIECAM16_to_CAM16UCS:inp:FieldsAreNotReal',...
	'1st input <inp> fields must be real arrays (not complex).')
tmp = structfun(@(a){class(a)},inp);
assert(isequal(tmp{:}),...
	'SC:CIECAM16_to_CAM16UCS:inp:FieldsAreNotSameClass',...
	'1st input <inp> fields must be arrays of the same class.')
tmp = structfun(@(a){size(a)},inp);
assert(isequal(tmp{:}),...
	'SC:CIECAM16_to_CAM16UCS:inp:FieldsAreNotSameSize',...
	'1st input <inp> fields must be arrays of the same size.')
isz = tmp{1};
isz(max(2,find([isz==1,true],1,'first'))) = 3;
%
assert(isfield(inp,'J'),...
	'SC:CIECAM16_to_CAM16UCS:inp:MissingField_J',...
	'Input <inp> must contain the field "J".')
assert(isfield(inp,'h'),...
	'SC:CIECAM16_to_CAM16UCS:inp:MissingField_h',...
	'Input <inp> must contain the field "h".')
%
mfname = 'CAM16UCS_parameters';
assert(isstruct(prm)&&isscalar(prm),...
	'SC:CIECAM16_to_CAM16UCS:prm:NotScalarStruct',...
	'2nd input <prm> must be a scalar structure.')
assert(strcmp(prm.mfname,mfname),...
	'SC:CIECAM16_to_CAM16UCS:prm:UnknownStructOrigin',...
	'2nd input <prm> must be the structure returned by "%s.m".',mfname)
%
iHF = strcmpi('HF',prm.suffix(end-1:end));
%
if iHF % Hellwig & Fairchild parameters
	assert(isfield(inp,'C'),...
		'SC:CIECAM16_to_CAM16UCS:inp:MissingField_C',...
		'Input <inp> must contain the field "C".')
	C = inp.C(:);
else
	assert(isfield(inp,'M'),...
		'SC:CIECAM16_to_CAM16UCS:inp:MissingField_M',...
		'Input <inp> must contain the field "M".')
	M = inp.M(:);
end
J = inp.J(:);
h = inp.h(:);
%
%% JMh2Jab %%
%
Jp = (1 + 100*prm.c1) .* J ./ (1 + prm.c1*J);
%
if nargin>2&&isd
	Jp = Jp ./ prm.K_L;
end
%
if iHF % Hellwig & Fairchild parameters
	Cp = prm.n * log(1 + prm.k*C) ./ prm.k;
	ap = Cp .* cosd(h);
	bp = Cp .* sind(h);
else
	Mp = (1 ./ prm.c2) * log(1 + prm.c2 * M);
	ap = Mp .* cosd(h);
	bp = Mp .* sind(h);
end
%
Jab = reshape([Jp,ap,bp],isz);
%
suffix = prm.suffix;
%
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%CIECAM16_to_CAM16UCS
% Copyright (c) 2017-2026 Stephen Cobeldick
%
% Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
%
% The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
%
% THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%license