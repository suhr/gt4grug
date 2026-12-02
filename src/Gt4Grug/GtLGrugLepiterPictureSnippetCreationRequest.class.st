Class {
	#name : 'GtLGrugLepiterPictureSnippetCreationRequest',
	#superclass : 'GtLGrugLepiterSnippetCreationRequest',
	#instVars : [
		'urlString',
		'caption',
		'previewHeight'
	],
	#category : 'Gt4Grug',
	#package : 'Gt4Grug'
}

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest class >> jsonSchemaLabel [
	^ 'PictureSnippet'
]

{ #category : 'building' }
GtLGrugLepiterPictureSnippetCreationRequest >> buildSnippetFor: aTool [
	| snippet |
	snippet := LePictureSnippet empty urlString: (self databaseUrlStringFor: aTool).
	caption ifNotNil: [ snippet caption: caption asString ].
	previewHeight ifNotNil: [ snippet previewHeight: previewHeight ].
	^ snippet
]

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest >> caption [
	^ caption
]

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest >> caption: anObject [
	caption := anObject
]

{ #category : 'magritte descriptions' }
GtLGrugLepiterPictureSnippetCreationRequest >> captionDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'Caption';
		comment: 'Optional caption for the picture.';
		accessor: #caption;
		yourself
]

{ #category : 'building' }
GtLGrugLepiterPictureSnippetCreationRequest >> databaseUrlStringFor: aTool [
	"Answer the picture URL, copying a local file into the database attachments unless it is already an attachment."

	| pictureString urlUtility url database |
	pictureString := self urlString asString.
	(pictureString beginsWith: 'attachments') ifTrue: [ ^ pictureString ].

	urlUtility := GtUrlStringUtility new
			rootDirectory: aTool database localStoreRootDirectory;
			urlString: pictureString.
	urlUtility isValid ifFalse: [ ^ pictureString ].
	url := urlUtility urlString asZnUrl.
	url isFile ifFalse: [ ^ pictureString ].

	database := aTool database isLogicalDatabase
			ifTrue: [ aTool database primaryDB ]
			ifFalse: [ aTool database ].
	^ database addAttachmentByCopy: pictureString asFileReference
]

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest >> previewHeight [
	^ previewHeight
]

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest >> previewHeight: anObject [
	previewHeight := anObject
]

{ #category : 'magritte descriptions' }
GtLGrugLepiterPictureSnippetCreationRequest >> previewHeightDescription [
	<magritteDescription>
	^ MANumberDescription new
		label: 'Preview height';
		comment: 'Optional preview height in pixels.';
		accessor: #previewHeight;
		yourself
]

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest >> urlString [
	^ urlString
]

{ #category : 'accessing' }
GtLGrugLepiterPictureSnippetCreationRequest >> urlString: anObject [
	urlString := anObject
]

{ #category : 'magritte descriptions' }
GtLGrugLepiterPictureSnippetCreationRequest >> urlStringDescription [
	<magritteDescription>
	^ MAStringDescription new
		label: 'URL string';
		comment: 'URL of the picture to display.';
		accessor: #urlString;
		beRequired;
		yourself
]

{ #category : 'validation' }
GtLGrugLepiterPictureSnippetCreationRequest >> validateArgumentsAndOnError: aBlock [
	(urlString isNil or: [ urlString asString trimBoth isEmpty ])
		ifTrue: [ ^ aBlock
				value: (GtLMissingArgumentDomainObject new
						arguments: self;
						missingArgument: 'urlString') ].
	(previewHeight notNil and: [ previewHeight < 0 ])
		ifTrue: [ ^ aBlock
				value: (GtLProblemDomainObject new
						description: 'Preview height must be equal or greater than 0') ]
]
