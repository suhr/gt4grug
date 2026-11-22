Extension { #name : 'GtLTools' }

{ #category : '*Gt4Grug' }
GtLTools class >> grugSearch [
	^ self
		withAll: {GtLGrugToolForListProjects new.
				GtLGrugToolForFd new.
				GtLGrugToolForRipgrep new.
				GtLGrugToolForReadFileLines new} asOrderedCollection
]
